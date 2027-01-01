#include "rein_player_backend_plugin.h"

#include "backend_texture.h"

#include <flutter_linux/flutter_linux.h>
#include <gio/gio.h>
#include <gio/gunixfdlist.h>
#include <gst/app/gstappsink.h>
#include <gst/gstdevice.h>
#include <gst/gstdevicemonitor.h>
#include <gst/video/video.h>
#include <gst/video/videooverlay.h>
#include <gdk-pixbuf/gdk-pixbuf.h>
#include <vlc/vlc.h>
#include <webkit2/webkit2.h>
#include <gdk/gdkwayland.h>
#include <gdk/gdkx.h>
#include <glib/gstdio.h>
#include <libbluray/bluray.h>
#include <vlc/libvlc_media_list.h>
#include <vlc/libvlc_media_list_player.h>

#include <algorithm>
#include <cerrno>
#include <array>
#include <atomic>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <mutex>
#include <string>
#include <utility>
#include <vector>
#include <unistd.h>

namespace {

constexpr char kChannelName[] = "rein_player/native_playback";
constexpr char kPluginDataKey[] = "rein-player-native-playback-plugin";
constexpr char kLiveScreenCaptureSourceDevice[] = "live-screen-capture";

struct FrameUpdate {
  FlTextureRegistrar* registrar;
  BackendTexture* texture;
  std::vector<uint8_t> pixels;
  uint32_t width;
  uint32_t height;
};

struct PortalCaptureRequest;

enum class Backend { kMpv, kGStreamer, kVlc };
enum class ScreenSaverInhibitService { kNone, kFreedesktop, kGnome, kKde };

struct Plugin {
  FlMethodChannel* channel = nullptr;
  FlView* view = nullptr;
  FlTextureRegistrar* texture_registrar = nullptr;
  BackendTexture* texture = nullptr;
  Backend backend = Backend::kMpv;
  GstElement* pipeline = nullptr;
  GstElement* video_sink = nullptr;
  GstElement* aspect_crop = nullptr;
  GstElement* video_flip = nullptr;
  GstElement* deinterlace = nullptr;
  GstElement* video_filter = nullptr;
  GstElement* video_balance = nullptr;
  GstElement* video_scale = nullptr;
  GstElement* video_resize_capsfilter = nullptr;
  GstElement* audio_volume = nullptr;
  GstElement* audio_equalizer = nullptr;
  bool audio_equalizer_enabled = false;
  std::vector<double> audio_equalizer_gains =
      std::vector<double>(10, 0.0);
  std::string gstreamer_audio_output_device;
  std::string active_gstreamer_audio_output_device;
  std::string vlc_audio_output_device;
  GstElement* gaussian_blur = nullptr;
  GstElement* gamma = nullptr;
  GstElement* video_crop = nullptr;
  double video_gamma = 1.0;
  double video_effect_sigma = 0.0;
  int video_direction = 0;
  std::string crop_aspect = "original";
  int crop_left = 0;
  int crop_right = 0;
  int crop_top = 0;
  int crop_bottom = 0;
  int crop_bottom_percent = 0;
  std::mutex video_resize_mutex;
  std::string video_resize_condition = "never";
  int video_resize_width = 1280;
  int video_resize_height = 720;
  std::string stereo_layout = "disabled";
  std::string stereo_eye = "left";
  std::string gstreamer_video_shader = "off";
  std::string gstreamer_video_shader_fragment;
  std::vector<std::string> gstreamer_video_shader_fragments;
  std::vector<std::string> gstreamer_video_post_resize_shader_fragments;
  bool video_deinterlace_enabled = false;
  std::string gstreamer_video_sink = "flutterTexture";
  std::string source_device;
  std::string audio_capture_device;
  guint bus_watch_id = 0;
  gulong about_to_finish_handler = 0;
  std::mutex transition_mutex;
  std::mutex stereo_mutex;
  std::string pending_next_uri;
  bool transition_armed = false;
  std::atomic<uint64_t> transition_count = 0;
  std::vector<gint64> chapter_starts;
  libvlc_instance_t* vlc_instance = nullptr;
  libvlc_media_player_t* vlc_player = nullptr;
  libvlc_media_list_player_t* vlc_list_player = nullptr;
  libvlc_media_list_t* vlc_media_list = nullptr;
  libvlc_event_manager_t* vlc_event_manager = nullptr;
  std::mutex vlc_transition_mutex;
  libvlc_media_t* vlc_pending_media = nullptr;
  std::string vlc_pending_mrl;
  int vlc_pending_media_index = -1;
  bool vlc_list_player_started = false;
  std::atomic<bool> vlc_transition_pending = false;
  std::atomic<bool> vlc_transition_failed = false;
  libvlc_time_t vlc_pending_seek_ms = -1;
  guint vlc_pending_seek_timeout_id = 0;
  std::mutex vlc_frame_mutex;
  std::vector<uint8_t> vlc_frame;
  uint32_t vlc_width = 0;
  uint32_t vlc_height = 0;
  double brightness = 0;
  double contrast = 0;
  double saturation = 0;
  double hue = 0;
  bool completed = false;
  std::string error;
  GDBusConnection* live_capture_connection = nullptr;
  gchar* live_capture_session_handle = nullptr;
  bool live_screen_capture = false;
  bool live_v4l2_audio_capture = false;
  GstElement* v4l2_timeshift_pipeline = nullptr;
  guint v4l2_timeshift_bus_watch_id = 0;
  std::string v4l2_timeshift_directory;
  std::string v4l2_timeshift_error;
  PortalCaptureRequest* active_portal_capture_request = nullptr;
  ScreenSaverInhibitService screen_saver_service =
      ScreenSaverInhibitService::kNone;
  guint screen_saver_cookie = 0;
};

constexpr std::array<double, 10> kAudioEqualizerFrequencies = {
    60, 170, 310, 600, 1000, 3000, 6000, 12000, 14000, 16000};

bool video_resize_condition_applies(const std::string& condition,
                                    int source_width,
                                    int source_height,
                                    int target_width,
                                    int target_height) {
  if (condition == "smallerThanTarget") {
    return source_width < target_width && source_height < target_height;
  }
  if (condition == "largerThanTarget") {
    return source_width > target_width || source_height > target_height;
  }
  return condition == "always";
}

std::pair<int, int> fit_video_dimensions(int target_width,
                                        int target_height,
                                        double display_aspect_ratio) {
  if (!std::isfinite(display_aspect_ratio) || display_aspect_ratio <= 0) {
    return {target_width, target_height};
  }
  int width = target_width;
  int height = static_cast<int>(
      std::lround(static_cast<double>(target_width) / display_aspect_ratio));
  if (height > target_height) {
    height = target_height;
    width = static_cast<int>(
        std::lround(static_cast<double>(target_height) *
                    display_aspect_ratio));
  }
  return {std::max(1, std::min(width, target_width)),
          std::max(1, std::min(height, target_height))};
}

double vlc_video_display_aspect_ratio(Plugin* plugin, double fallback) {
  gchar* aspect = libvlc_video_get_aspect_ratio(plugin->vlc_player);
  if (aspect == nullptr) return fallback;
  gchar** values = g_strsplit(aspect, ":", 2);
  char* numerator_end = nullptr;
  char* denominator_end = nullptr;
  const double numerator =
      values[0] == nullptr ? 0 : g_ascii_strtod(values[0], &numerator_end);
  const double denominator =
      values[1] == nullptr ? 0 : g_ascii_strtod(values[1], &denominator_end);
  const bool valid =
      values[0] != nullptr && values[1] != nullptr &&
      numerator_end != values[0] && *numerator_end == '\0' &&
      denominator_end != values[1] && *denominator_end == '\0' &&
      std::isfinite(numerator) && std::isfinite(denominator) &&
      numerator > 0 && denominator > 0;
  const double result = valid ? numerator / denominator : fallback;
  g_strfreev(values);
  libvlc_free(aspect);
  return result;
}

void apply_gstreamer_video_resize_caps(Plugin* plugin, GstCaps* input_caps) {
  GstElement* caps_filter = nullptr;
  std::string condition;
  int target_width = 0;
  int target_height = 0;
  {
    std::lock_guard<std::mutex> lock(plugin->video_resize_mutex);
    if (plugin->video_resize_capsfilter != nullptr) {
      caps_filter =
          GST_ELEMENT(gst_object_ref(plugin->video_resize_capsfilter));
    }
    condition = plugin->video_resize_condition;
    target_width = plugin->video_resize_width;
    target_height = plugin->video_resize_height;
  }
  if (caps_filter == nullptr) return;

  GstCaps* output_caps = nullptr;
  GstVideoInfo input_info;
  gst_video_info_init(&input_info);
  if (input_caps != nullptr &&
      gst_video_info_from_caps(&input_info, input_caps)) {
    const int source_width = GST_VIDEO_INFO_WIDTH(&input_info);
    const int source_height = GST_VIDEO_INFO_HEIGHT(&input_info);
    if (video_resize_condition_applies(condition, source_width, source_height,
                                        target_width, target_height)) {
      const double pixel_aspect =
          input_info.par_n > 0 && input_info.par_d > 0
              ? static_cast<double>(input_info.par_n) / input_info.par_d
              : 1.0;
      const double display_aspect =
          static_cast<double>(source_width) * pixel_aspect / source_height;
      const auto dimensions =
          fit_video_dimensions(target_width, target_height, display_aspect);
      output_caps = gst_caps_new_simple(
          "video/x-raw", "width", G_TYPE_INT, dimensions.first, "height",
          G_TYPE_INT, dimensions.second, "pixel-aspect-ratio",
          GST_TYPE_FRACTION, 1, 1, nullptr);
    }
  }
  g_object_set(caps_filter, "caps", output_caps, nullptr);
  if (output_caps != nullptr) gst_caps_unref(output_caps);
  gst_object_unref(caps_filter);
}

GstPadProbeReturn on_video_resize_caps(GstPad* pad,
                                       GstPadProbeInfo* info,
                                       gpointer user_data) {
  static_cast<void>(pad);
  if ((GST_PAD_PROBE_INFO_TYPE(info) & GST_PAD_PROBE_TYPE_EVENT_DOWNSTREAM) ==
      0) {
    return GST_PAD_PROBE_OK;
  }
  GstEvent* event = GST_PAD_PROBE_INFO_EVENT(info);
  if (event == nullptr || GST_EVENT_TYPE(event) != GST_EVENT_CAPS) {
    return GST_PAD_PROBE_OK;
  }
  GstCaps* caps = nullptr;
  gst_event_parse_caps(event, &caps);
  apply_gstreamer_video_resize_caps(static_cast<Plugin*>(user_data), caps);
  return GST_PAD_PROBE_OK;
}

bool set_gstreamer_audio_equalizer_bands(
    GstElement* equalizer,
    const std::vector<double>& gains,
    std::string* error) {
  if (gains.size() != kAudioEqualizerFrequencies.size()) {
    *error = "The audio equalizer requires exactly ten frequency bands.";
    return false;
  }
  g_object_set(equalizer, "num-bands",
               static_cast<guint>(kAudioEqualizerFrequencies.size()), nullptr);
  for (guint index = 0; index < kAudioEqualizerFrequencies.size(); ++index) {
    GObject* band =
        gst_child_proxy_get_child_by_index(GST_CHILD_PROXY(equalizer), index);
    if (band == nullptr) {
      *error = "GStreamer could not create the requested equalizer bands.";
      return false;
    }
    const double frequency = kAudioEqualizerFrequencies[index];
    const double bandwidth = frequency * 0.5;
    g_object_set(band, "freq", frequency, "bandwidth", bandwidth, "gain",
                 gains[index], nullptr);
    gst_object_unref(band);
  }
  return true;
}

bool configure_gstreamer_audio_equalizer(Plugin* plugin,
                                         GstElement* pipeline,
                                         std::string* error) {
  if (!plugin->audio_equalizer_enabled) {
    g_object_set(pipeline, "audio-filter", nullptr, nullptr);
    plugin->audio_equalizer = nullptr;
    return true;
  }

  GstElement* equalizer = plugin->audio_equalizer;
  const bool created = equalizer == nullptr;
  if (created) {
    equalizer = gst_element_factory_make("equalizer-nbands", nullptr);
  }
  if (equalizer == nullptr) {
    *error = "The GStreamer N-band equalizer plugin is unavailable.";
    return false;
  }
  if (!set_gstreamer_audio_equalizer_bands(
          equalizer, plugin->audio_equalizer_gains, error)) {
    if (created) gst_object_unref(equalizer);
    return false;
  }
  g_object_set(pipeline, "audio-filter", equalizer, nullptr);
  if (created) gst_object_unref(equalizer);
  plugin->audio_equalizer = equalizer;
  return true;
}

double interpolate_equalizer_gain(double frequency,
                                  const std::vector<double>& gains) {
  if (frequency <= kAudioEqualizerFrequencies.front()) return gains.front();
  for (size_t index = 1; index < kAudioEqualizerFrequencies.size(); ++index) {
    const double upper = kAudioEqualizerFrequencies[index];
    if (frequency <= upper) {
      const double lower = kAudioEqualizerFrequencies[index - 1];
      const double fraction =
          (std::log(frequency) - std::log(lower)) /
          (std::log(upper) - std::log(lower));
      return gains[index - 1] + (gains[index] - gains[index - 1]) * fraction;
    }
  }
  return gains.back();
}

bool apply_vlc_audio_equalizer(Plugin* plugin, std::string* error) {
  if (plugin->vlc_player == nullptr) return true;
  if (!plugin->audio_equalizer_enabled) {
    if (libvlc_media_player_set_equalizer(plugin->vlc_player, nullptr) != 0) {
      *error = "libVLC could not disable the audio equalizer.";
      return false;
    }
    return true;
  }

  libvlc_equalizer_t* equalizer = libvlc_audio_equalizer_new();
  if (equalizer == nullptr) {
    *error = "libVLC could not create an audio equalizer.";
    return false;
  }
  const unsigned band_count = libvlc_audio_equalizer_get_band_count();
  for (unsigned index = 0; index < band_count; ++index) {
    const double frequency =
        libvlc_audio_equalizer_get_band_frequency(index);
    const double gain = interpolate_equalizer_gain(
        frequency, plugin->audio_equalizer_gains);
    if (libvlc_audio_equalizer_set_amp_at_index(
            equalizer, static_cast<float>(gain), index) != 0) {
      libvlc_audio_equalizer_release(equalizer);
      *error = "libVLC rejected an audio equalizer band value.";
      return false;
    }
  }
  const int result =
      libvlc_media_player_set_equalizer(plugin->vlc_player, equalizer);
  libvlc_audio_equalizer_release(equalizer);
  if (result != 0) {
    *error = "libVLC could not apply the audio equalizer.";
    return false;
  }
  return true;
}

GstDevice* find_gstreamer_audio_device(const std::string& identifier,
                                       const char* device_class,
                                       std::string* error);

struct CaptureRequest {
  FlMethodCall* call;
  GDBusConnection* connection;
  gchar* output_path;
  gchar* expected_request_path;
  guint signal_subscription = 0;
  int references = 2;
  bool signal_reference_active = true;
  bool finished = false;
  int x;
  int y;
  int width;
  int height;
};

struct BrowserTab {
  GtkWidget* notebook;
  GtkWidget* page;
  GtkWidget* address_entry;
  WebKitWebView* web_view;
  GtkWidget* title_label;
};

enum class PortalCapturePhase {
  kCreateSession,
  kSelectSources,
  kStart,
  kOpenPipeWireRemote,
};

struct LivePipCaptureOptions {
  bool enabled = false;
  int area1_x = 0;
  int area1_y = 0;
  int area1_width = 0;
  int area1_height = 0;
  int area2_x = 0;
  int area2_y = 0;
  int area2_width = 0;
  int area2_height = 0;
  int primary_area = 1;
  int size_percent = 50;
  int horizontal_position = 50;
  int vertical_position = 50;
};

struct PortalCaptureRequest {
  Plugin* plugin;
  FlMethodCall* call;
  GDBusConnection* connection;
  LivePipCaptureOptions pip;
  int frame_rate = 30;
  double smoothing_sigma = 0.0;
  bool include_cursor = true;
  bool split = false;
  int display_x = 0;
  int display_y = 0;
  int display_width = 0;
  int display_height = 0;
  gchar* expected_request_path = nullptr;
  gchar* session_handle = nullptr;
  guint signal_subscription = 0;
  guint node_id = 0;
  PortalCapturePhase phase = PortalCapturePhase::kCreateSession;
  int references = 1;
  bool finished = false;
};

struct PortalCaptureMethodCall {
  PortalCaptureRequest* request;
  PortalCapturePhase phase;
};

GtkWidget* browser_window = nullptr;
GtkWidget* browser_notebook = nullptr;

bool create_live_screen_capture_pipeline(Plugin* plugin,
                                         int pipewire_fd,
                                         guint node_id,
                                         int frame_rate,
                                         double smoothing_sigma,
                                         std::string* error);
bool create_live_screen_pip_capture_pipeline(
    Plugin* plugin,
    int pipewire_fd,
    guint node_id,
    int frame_rate,
    double smoothing_sigma,
    int display_x,
    int display_y,
    int display_width,
    int display_height,
    const LivePipCaptureOptions& options,
    std::string* error);
void finish_portal_capture_request(PortalCaptureRequest* request,
                                  const gchar* error_message,
                                  bool interrupted = false);
void send_portal_capture_request(PortalCaptureRequest* request,
                                 PortalCapturePhase phase,
                                 const gchar* interface_name,
                                 const gchar* method_name,
                                 GVariant* parameters,
                                 const gchar* handle_token);
void on_live_capture_pipewire_remote_opened(GObject* object,
                                            GAsyncResult* result,
                                            gpointer user_data);

void respond(FlMethodCall* call, FlValue* value) {
  g_autoptr(FlMethodResponse) response =
      FL_METHOD_RESPONSE(fl_method_success_response_new(value));
  fl_method_call_respond(call, response, nullptr);
}

void respond_error(FlMethodCall* call,
                   const char* code,
                   const std::string& message) {
  g_autoptr(FlMethodResponse) response =
      FL_METHOD_RESPONSE(fl_method_error_response_new(
          code, message.c_str(), nullptr));
  fl_method_call_respond(call, response, nullptr);
}

bool normalize_browser_uri(std::string* uri, std::string* error_message) {
  if (uri->find("://") == std::string::npos) {
    *uri = "https://" + *uri;
  }
  GError* error = nullptr;
  GUri* parsed = g_uri_parse(uri->c_str(), G_URI_FLAGS_NONE, &error);
  if (parsed == nullptr) {
    *error_message = error == nullptr ? "Enter a valid web address."
                                      : error->message;
    g_clear_error(&error);
    return false;
  }
  const gchar* scheme = g_uri_get_scheme(parsed);
  const gchar* host = g_uri_get_host(parsed);
  const bool valid = scheme != nullptr && host != nullptr && *host != '\0' &&
                     (g_ascii_strcasecmp(scheme, "http") == 0 ||
                      g_ascii_strcasecmp(scheme, "https") == 0);
  g_uri_unref(parsed);
  if (!valid) {
    *error_message = "Only HTTP and HTTPS addresses are supported.";
  }
  return valid;
}

bool is_http_uri(const gchar* uri) {
  if (uri == nullptr) {
    return false;
  }
  GError* error = nullptr;
  GUri* parsed = g_uri_parse(uri, G_URI_FLAGS_NONE, &error);
  if (parsed == nullptr) {
    g_clear_error(&error);
    return false;
  }
  const gchar* scheme = g_uri_get_scheme(parsed);
  const gchar* host = g_uri_get_host(parsed);
  const bool valid = scheme != nullptr && host != nullptr && *host != '\0' &&
                     (g_ascii_strcasecmp(scheme, "http") == 0 ||
                      g_ascii_strcasecmp(scheme, "https") == 0);
  g_uri_unref(parsed);
  return valid;
}

void on_browser_address_activate(GtkEntry* entry, gpointer user_data) {
  auto* tab = static_cast<BrowserTab*>(user_data);
  std::string uri = gtk_entry_get_text(entry);
  std::string error;
  if (!normalize_browser_uri(&uri, &error)) {
    gtk_widget_set_tooltip_text(GTK_WIDGET(entry), error.c_str());
    return;
  }
  gtk_widget_set_tooltip_text(GTK_WIDGET(entry), nullptr);
  webkit_web_view_load_uri(tab->web_view, uri.c_str());
}

void on_browser_load_changed(WebKitWebView* web_view,
                             WebKitLoadEvent event,
                             gpointer user_data) {
  auto* tab = static_cast<BrowserTab*>(user_data);
  if (event == WEBKIT_LOAD_COMMITTED) {
    const gchar* uri = webkit_web_view_get_uri(web_view);
    if (uri != nullptr) {
      gtk_entry_set_text(GTK_ENTRY(tab->address_entry), uri);
    }
  }
}

void on_browser_title_changed(GObject* object,
                              GParamSpec* property,
                              gpointer user_data) {
  static_cast<void>(property);
  auto* tab = static_cast<BrowserTab*>(user_data);
  const gchar* title =
      webkit_web_view_get_title(WEBKIT_WEB_VIEW(object));
  gtk_label_set_text(GTK_LABEL(tab->title_label),
                     title == nullptr || *title == '\0' ? "New Tab" : title);
}

gboolean on_browser_decide_policy(WebKitWebView* web_view,
                                  WebKitPolicyDecision* decision,
                                  WebKitPolicyDecisionType decision_type,
                                  gpointer user_data) {
  static_cast<void>(web_view);
  static_cast<void>(user_data);
  if (decision_type != WEBKIT_POLICY_DECISION_TYPE_NAVIGATION_ACTION) {
    return FALSE;
  }
  auto* navigation =
      WEBKIT_NAVIGATION_POLICY_DECISION(decision);
#if WEBKIT_CHECK_VERSION(2, 40, 0)
  WebKitNavigationAction* action =
      webkit_navigation_policy_decision_get_navigation_action(navigation);
  WebKitURIRequest* request = webkit_navigation_action_get_request(action);
#else
  WebKitURIRequest* request =
      webkit_navigation_policy_decision_get_request(navigation);
#endif
  if (is_http_uri(webkit_uri_request_get_uri(request))) {
    return FALSE;
  }
  webkit_policy_decision_ignore(decision);
  return TRUE;
}

void on_browser_go_back(GtkButton* button, gpointer user_data) {
  static_cast<void>(button);
  auto* tab = static_cast<BrowserTab*>(user_data);
  if (webkit_web_view_can_go_back(tab->web_view)) {
    webkit_web_view_go_back(tab->web_view);
  }
}

void on_browser_go_forward(GtkButton* button, gpointer user_data) {
  static_cast<void>(button);
  auto* tab = static_cast<BrowserTab*>(user_data);
  if (webkit_web_view_can_go_forward(tab->web_view)) {
    webkit_web_view_go_forward(tab->web_view);
  }
}

void on_browser_reload(GtkButton* button, gpointer user_data) {
  static_cast<void>(button);
  auto* tab = static_cast<BrowserTab*>(user_data);
  webkit_web_view_reload(tab->web_view);
}

void on_browser_tab_close(GtkButton* button, gpointer user_data) {
  static_cast<void>(button);
  auto* tab = static_cast<BrowserTab*>(user_data);
  GtkWidget* notebook = tab->notebook;
  const gint page = gtk_notebook_page_num(
      GTK_NOTEBOOK(notebook), tab->page);
  if (page >= 0) {
    gtk_notebook_remove_page(GTK_NOTEBOOK(notebook), page);
  }
  if (gtk_notebook_get_n_pages(GTK_NOTEBOOK(notebook)) == 0 &&
      browser_window != nullptr) {
    gtk_widget_destroy(browser_window);
  }
}

void destroy_browser_tab(gpointer user_data) {
  delete static_cast<BrowserTab*>(user_data);
}

BrowserTab* create_browser_tab(const gchar* uri) {
  GtkWidget* page = gtk_box_new(GTK_ORIENTATION_VERTICAL, 6);
  GtkWidget* toolbar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 4);
  GtkWidget* back = gtk_button_new_from_icon_name(
      "go-previous", GTK_ICON_SIZE_BUTTON);
  GtkWidget* forward = gtk_button_new_from_icon_name(
      "go-next", GTK_ICON_SIZE_BUTTON);
  GtkWidget* reload = gtk_button_new_from_icon_name(
      "view-refresh", GTK_ICON_SIZE_BUTTON);
  GtkWidget* address_entry = gtk_entry_new();
  gtk_entry_set_placeholder_text(GTK_ENTRY(address_entry), "https://");
  GtkWidget* web_view = webkit_web_view_new();
  GtkWidget* scrolled = gtk_scrolled_window_new(nullptr, nullptr);
  GtkWidget* tab_header = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 4);
  GtkWidget* title_label = gtk_label_new("New Tab");
  GtkWidget* close = gtk_button_new_from_icon_name(
      "window-close", GTK_ICON_SIZE_MENU);

  auto* tab = new BrowserTab{
      browser_notebook, page, address_entry, WEBKIT_WEB_VIEW(web_view),
      title_label};
  g_object_set_data_full(
      G_OBJECT(page), "rein-player-browser-tab", tab, destroy_browser_tab);
  g_signal_connect(back, "clicked", G_CALLBACK(on_browser_go_back), tab);
  g_signal_connect(forward, "clicked", G_CALLBACK(on_browser_go_forward), tab);
  g_signal_connect(reload, "clicked", G_CALLBACK(on_browser_reload), tab);
  g_signal_connect(address_entry, "activate",
                   G_CALLBACK(on_browser_address_activate), tab);
  g_signal_connect(web_view, "load-changed",
                   G_CALLBACK(on_browser_load_changed), tab);
  g_signal_connect(web_view, "notify::title",
                   G_CALLBACK(on_browser_title_changed), tab);
  g_signal_connect(web_view, "decide-policy",
                   G_CALLBACK(on_browser_decide_policy), tab);
  g_signal_connect(close, "clicked", G_CALLBACK(on_browser_tab_close), tab);

  gtk_button_set_relief(GTK_BUTTON(close), GTK_RELIEF_NONE);
  gtk_box_pack_start(GTK_BOX(toolbar), back, FALSE, FALSE, 0);
  gtk_box_pack_start(GTK_BOX(toolbar), forward, FALSE, FALSE, 0);
  gtk_box_pack_start(GTK_BOX(toolbar), reload, FALSE, FALSE, 0);
  gtk_box_pack_start(GTK_BOX(toolbar), address_entry, TRUE, TRUE, 0);
  gtk_box_pack_start(GTK_BOX(page), toolbar, FALSE, FALSE, 0);
  gtk_container_add(GTK_CONTAINER(scrolled), web_view);
  gtk_box_pack_start(GTK_BOX(page), scrolled, TRUE, TRUE, 0);

  gtk_widget_set_hexpand(title_label, TRUE);
  gtk_box_pack_start(GTK_BOX(tab_header), title_label, TRUE, TRUE, 0);
  gtk_box_pack_start(GTK_BOX(tab_header), close, FALSE, FALSE, 0);
  const gint page_index =
      gtk_notebook_append_page(GTK_NOTEBOOK(browser_notebook), page, tab_header);
  gtk_notebook_set_current_page(GTK_NOTEBOOK(browser_notebook), page_index);
  gtk_widget_show_all(page);
  gtk_widget_show_all(tab_header);
  if (uri != nullptr && *uri != '\0') {
    gtk_entry_set_text(GTK_ENTRY(address_entry), uri);
    webkit_web_view_load_uri(tab->web_view, uri);
  } else {
    webkit_web_view_load_uri(tab->web_view, "about:blank");
  }
  return tab;
}

void on_browser_new_tab(GtkButton* button, gpointer user_data) {
  static_cast<void>(button);
  static_cast<void>(user_data);
  create_browser_tab(nullptr);
}

void on_browser_window_destroy(GtkWidget* window, gpointer user_data) {
  static_cast<void>(user_data);
  if (browser_window == window) {
    browser_window = nullptr;
    browser_notebook = nullptr;
  }
}

bool open_browser_window(const gchar* requested_uri,
                        std::string* error_message) {
  if (requested_uri == nullptr) {
    *error_message = "A web address is required.";
    return false;
  }
  std::string uri = requested_uri;
  if (!normalize_browser_uri(&uri, error_message)) {
    return false;
  }

  if (browser_window == nullptr) {
    browser_window = gtk_window_new(GTK_WINDOW_TOPLEVEL);
    gtk_window_set_title(GTK_WINDOW(browser_window), "Rein Player Browser");
    gtk_window_set_default_size(GTK_WINDOW(browser_window), 1100, 760);
    gtk_window_set_position(GTK_WINDOW(browser_window), GTK_WIN_POS_CENTER);
    g_signal_connect(browser_window, "destroy",
                     G_CALLBACK(on_browser_window_destroy), nullptr);
    GtkWidget* root = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4);
    GtkWidget* toolbar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 4);
    GtkWidget* new_tab = gtk_button_new_from_icon_name(
        "tab-new", GTK_ICON_SIZE_BUTTON);
    browser_notebook = gtk_notebook_new();
    gtk_notebook_set_scrollable(GTK_NOTEBOOK(browser_notebook), TRUE);
    g_signal_connect(new_tab, "clicked", G_CALLBACK(on_browser_new_tab), nullptr);
    gtk_box_pack_start(GTK_BOX(toolbar), new_tab, FALSE, FALSE, 0);
    gtk_box_pack_start(GTK_BOX(root), toolbar, FALSE, FALSE, 4);
    gtk_box_pack_start(GTK_BOX(root), browser_notebook, TRUE, TRUE, 0);
    gtk_container_add(GTK_CONTAINER(browser_window), root);
  }

  gtk_window_present(GTK_WINDOW(browser_window));
  create_browser_tab(uri.c_str());
  gtk_widget_show_all(browser_window);
  return true;
}

const gchar* get_string_argument(FlValue* arguments, const gchar* key) {
  FlValue* value = arguments == nullptr
                       ? nullptr
                       : fl_value_lookup_string(arguments, key);
  if (value == nullptr || fl_value_get_type(value) != FL_VALUE_TYPE_STRING) {
    return nullptr;
  }
  return fl_value_get_string(value);
}

double get_number_argument(FlValue* arguments,
                           const gchar* key,
                           double default_value) {
  FlValue* value = arguments == nullptr
                       ? nullptr
                       : fl_value_lookup_string(arguments, key);
  if (value == nullptr) {
    return default_value;
  }
  switch (fl_value_get_type(value)) {
    case FL_VALUE_TYPE_INT:
      return static_cast<double>(fl_value_get_int(value));
    case FL_VALUE_TYPE_FLOAT:
      return fl_value_get_float(value);
    default:
      return default_value;
  }
}

bool get_bool_argument(FlValue* arguments, const gchar* key) {
  FlValue* value = arguments == nullptr
                       ? nullptr
                       : fl_value_lookup_string(arguments, key);
  return value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_BOOL &&
         fl_value_get_bool(value);
}

gboolean publish_frame_on_main_context(gpointer user_data) {
  auto* update = static_cast<FrameUpdate*>(user_data);
  backend_texture_set_pixels(update->texture, update->pixels.data(),
                             update->width, update->height);
  fl_texture_registrar_mark_texture_frame_available(
      update->registrar, FL_TEXTURE(update->texture));
  g_object_unref(update->texture);
  g_object_unref(update->registrar);
  delete update;
  return G_SOURCE_REMOVE;
}

guintptr get_gstreamer_overlay_handle(Plugin* plugin) {
  if (plugin->view == nullptr) {
    return 0;
  }
  GdkWindow* window = gtk_widget_get_window(GTK_WIDGET(plugin->view));
  if (window == nullptr) {
    return 0;
  }
  if (!gdk_window_ensure_native(window)) {
    return 0;
  }
  GdkDisplay* display = gdk_window_get_display(window);
  if (GDK_IS_X11_DISPLAY(display)) {
    return static_cast<guintptr>(GDK_WINDOW_XID(window));
  }
  if (GDK_IS_WAYLAND_DISPLAY(display)) {
    return reinterpret_cast<guintptr>(
        gdk_wayland_window_get_wl_surface(window));
  }
  return 0;
}

void publish_frame(Plugin* plugin,
                   std::vector<uint8_t> pixels,
                   uint32_t width,
                   uint32_t height) {
  if (pixels.empty() || width == 0 || height == 0 ||
      width > G_MAXUINT / 4 ||
      height > G_MAXSIZE / (static_cast<size_t>(width) * 4) ||
      pixels.size() <
          static_cast<size_t>(width) * static_cast<size_t>(height) * 4) {
    return;
  }
  auto* update = new FrameUpdate{
      FL_TEXTURE_REGISTRAR(g_object_ref(plugin->texture_registrar)),
      BACKEND_TEXTURE(g_object_ref(plugin->texture)),
      std::move(pixels),
      width,
      height,
  };
  GSource* source = g_idle_source_new();
  g_source_set_callback(
      source, G_SOURCE_FUNC(publish_frame_on_main_context), update, nullptr);
  g_source_attach(source, g_main_context_default());
  g_source_unref(source);
}

void close_live_screen_capture_session(Plugin* plugin) {
  if (plugin->live_capture_connection != nullptr &&
      plugin->live_capture_session_handle != nullptr) {
    g_dbus_connection_call(
        plugin->live_capture_connection, "org.freedesktop.portal.Desktop",
        plugin->live_capture_session_handle, "org.freedesktop.portal.Session",
        "Close", g_variant_new("()"), nullptr, G_DBUS_CALL_FLAGS_NONE, -1,
        nullptr, nullptr, nullptr);
  }
  g_clear_object(&plugin->live_capture_connection);
  g_clear_pointer(&plugin->live_capture_session_handle, g_free);
  plugin->live_screen_capture = false;
}

void destroy_gstreamer_pipeline(Plugin* plugin) {
  if (plugin->pipeline == nullptr) {
    close_live_screen_capture_session(plugin);
    plugin->live_v4l2_audio_capture = false;
    plugin->audio_volume = nullptr;
    plugin->audio_equalizer = nullptr;
    plugin->audio_capture_device.clear();
    return;
  }
  if (plugin->about_to_finish_handler != 0) {
    g_signal_handler_disconnect(plugin->pipeline,
                                plugin->about_to_finish_handler);
    plugin->about_to_finish_handler = 0;
  }
  {
    std::lock_guard<std::mutex> lock(plugin->transition_mutex);
    plugin->pending_next_uri.clear();
    plugin->transition_armed = false;
  }
  gst_element_set_state(plugin->pipeline, GST_STATE_NULL);
  {
    std::lock_guard<std::mutex> lock(plugin->video_resize_mutex);
    plugin->video_scale = nullptr;
    plugin->video_resize_capsfilter = nullptr;
  }
  if (plugin->bus_watch_id != 0) {
    g_source_remove(plugin->bus_watch_id);
    plugin->bus_watch_id = 0;
  }
  gst_object_unref(plugin->pipeline);
  plugin->pipeline = nullptr;
  plugin->active_gstreamer_audio_output_device.clear();
  plugin->video_sink = nullptr;
  plugin->audio_volume = nullptr;
  plugin->audio_equalizer = nullptr;
  plugin->aspect_crop = nullptr;
  plugin->video_balance = nullptr;
  plugin->gaussian_blur = nullptr;
  plugin->gamma = nullptr;
  plugin->video_crop = nullptr;
  plugin->video_flip = nullptr;
  plugin->deinterlace = nullptr;
  plugin->video_filter = nullptr;
  close_live_screen_capture_session(plugin);
  plugin->live_v4l2_audio_capture = false;
  plugin->audio_capture_device.clear();
}

void on_gstreamer_about_to_finish(GstElement* playbin, gpointer user_data) {
  auto* plugin = static_cast<Plugin*>(user_data);
  std::lock_guard<std::mutex> lock(plugin->transition_mutex);
  if (plugin->pending_next_uri.empty()) {
    return;
  }
  g_object_set(playbin, "uri", plugin->pending_next_uri.c_str(), nullptr);
  plugin->transition_armed = true;
}

void append_chapter_starts(const GList* entries,
                           std::vector<gint64>* chapter_starts) {
  for (const GList* entry_node = entries; entry_node != nullptr;
       entry_node = entry_node->next) {
    auto* entry = static_cast<GstTocEntry*>(entry_node->data);
    if (gst_toc_entry_get_entry_type(entry) == GST_TOC_ENTRY_TYPE_CHAPTER) {
      gint64 start = -1;
      gint64 stop = -1;
      if (gst_toc_entry_get_start_stop_times(entry, &start, &stop) &&
          start >= 0) {
        chapter_starts->push_back(start);
      }
    }
    append_chapter_starts(gst_toc_entry_get_sub_entries(entry),
                          chapter_starts);
  }
}

bool skip_gstreamer_chapter(Plugin* plugin, bool forward) {
  if (plugin->pipeline == nullptr) {
    return false;
  }
  if (plugin->chapter_starts.size() < 2) {
    return false;
  }

  gint64 position = 0;
  if (!gst_element_query_position(plugin->pipeline, GST_FORMAT_TIME,
                                 &position)) {
    return false;
  }
  const gint64 tolerance = GST_SECOND / 2;
  gint64 target = -1;
  if (forward) {
    for (const auto start : plugin->chapter_starts) {
      if (start > position + tolerance) {
        target = start;
        break;
      }
    }
  } else {
    for (auto chapter = plugin->chapter_starts.rbegin();
         chapter != plugin->chapter_starts.rend(); ++chapter) {
      if (*chapter < position - tolerance) {
        target = *chapter;
        break;
      }
    }
  }
  return target >= 0 &&
         gst_element_seek_simple(
             plugin->pipeline, GST_FORMAT_TIME,
             static_cast<GstSeekFlags>(GST_SEEK_FLAG_FLUSH |
                                       GST_SEEK_FLAG_ACCURATE),
             target);
}

bool skip_vlc_chapter(Plugin* plugin, bool forward) {
  if (plugin->vlc_player == nullptr) {
    return false;
  }
  const int chapter_count =
      libvlc_media_player_get_chapter_count(plugin->vlc_player);
  const int current_chapter =
      libvlc_media_player_get_chapter(plugin->vlc_player);
  if (chapter_count < 2 || current_chapter < 0) {
    return false;
  }
  if (forward) {
    if (current_chapter + 1 >= chapter_count) return false;
    libvlc_media_player_next_chapter(plugin->vlc_player);
  } else {
    if (current_chapter <= 0) return false;
    libvlc_media_player_previous_chapter(plugin->vlc_player);
  }
  return true;
}

void apply_gstreamer_video_properties(Plugin* plugin) {
  if (plugin->video_balance == nullptr) {
    return;
  }
  g_object_set(plugin->video_balance,
               "brightness", plugin->brightness / 100.0,
               "contrast", 1.0 + plugin->contrast / 100.0,
               "saturation", 1.0 + plugin->saturation / 100.0,
               "hue", plugin->hue * G_PI / 180.0, nullptr);
}

void apply_gstreamer_video_gamma(Plugin* plugin) {
  if (plugin->gamma != nullptr) {
    g_object_set(plugin->gamma, "gamma", plugin->video_gamma, nullptr);
  }
  if (plugin->gaussian_blur != nullptr) {
    g_object_set(plugin->gaussian_blur, "sigma", plugin->video_effect_sigma,
                 nullptr);
  }
}

void apply_gstreamer_video_geometry(Plugin* plugin) {
  if (plugin->aspect_crop != nullptr) {
    int numerator = 0;
    int denominator = 1;
    if (plugin->crop_aspect == "ratio4x3") {
      numerator = 4;
      denominator = 3;
    } else if (plugin->crop_aspect == "ratio16x9") {
      numerator = 16;
      denominator = 9;
    } else if (plugin->crop_aspect == "ratio21x9") {
      numerator = 21;
      denominator = 9;
    } else if (plugin->crop_aspect == "ratio16x10") {
      numerator = 16;
      denominator = 10;
    } else if (plugin->crop_aspect == "ratio185x100") {
      numerator = 37;
      denominator = 20;
    } else if (plugin->crop_aspect == "ratio235x100") {
      numerator = 47;
      denominator = 20;
    } else if (plugin->crop_aspect == "square") {
      numerator = 1;
      denominator = 1;
    }

    GValue aspect_ratio = G_VALUE_INIT;
    g_value_init(&aspect_ratio, GST_TYPE_FRACTION);
    gst_value_set_fraction(&aspect_ratio, numerator, denominator);
    g_object_set_property(G_OBJECT(plugin->aspect_crop), "aspect-ratio",
                          &aspect_ratio);
    g_value_unset(&aspect_ratio);
  }
  if (plugin->video_flip != nullptr) {
    g_object_set(plugin->video_flip, "video-direction", plugin->video_direction,
                 nullptr);
    g_object_set(plugin->deinterlace, "mode",
                 plugin->video_deinterlace_enabled ? 1 : 2, nullptr);
  }
}

void apply_gstreamer_stereo_crop_caps(Plugin* plugin, GstCaps* caps) {
  if (plugin->video_crop == nullptr || caps == nullptr ||
      gst_caps_is_empty(caps)) {
    return;
  }
  std::lock_guard<std::mutex> lock(plugin->stereo_mutex);
  const GstStructure* structure = gst_caps_get_structure(caps, 0);
  int width = 0;
  int height = 0;
  if (!gst_structure_get_int(structure, "width", &width) ||
      !gst_structure_get_int(structure, "height", &height)) {
    return;
  }
  int left = 0;
  int right = 0;
  int top = 0;
  int bottom = 0;
  if (plugin->stereo_layout == "sideBySide") {
    if (plugin->stereo_eye == "left") {
      right = width / 2;
    } else {
      left = width / 2;
    }
  } else if (plugin->stereo_layout == "topBottom") {
    if (plugin->stereo_eye == "left") {
      bottom = height / 2;
    } else {
      top = height / 2;
    }
  }
  left += plugin->crop_left;
  right += plugin->crop_right;
  top += plugin->crop_top;
  const int base_height = std::max(
      height - top - bottom - plugin->crop_top - plugin->crop_bottom, 0);
  const int percentage_crop =
      (base_height * plugin->crop_bottom_percent + 50) / 100;
  bottom += plugin->crop_bottom + percentage_crop;
  const int max_horizontal_crop = std::max(width - 2, 0);
  const int max_vertical_crop = std::max(height - 2, 0);
  left = std::min(std::max(left, 0), max_horizontal_crop);
  right = std::min(std::max(right, 0), max_horizontal_crop - left);
  top = std::min(std::max(top, 0), max_vertical_crop);
  bottom = std::min(std::max(bottom, 0), max_vertical_crop - top);
  g_object_set(plugin->video_crop, "left", left, "right", right, "top", top,
               "bottom", bottom, nullptr);
}

GstPadProbeReturn on_video_crop_caps(GstPad* pad,
                                     GstPadProbeInfo* info,
                                     gpointer user_data) {
  static_cast<void>(pad);
  auto* plugin = static_cast<Plugin*>(user_data);
  GstEvent* event = GST_PAD_PROBE_INFO_EVENT(info);
  if (event != nullptr && GST_EVENT_TYPE(event) == GST_EVENT_CAPS) {
    GstCaps* caps = nullptr;
    gst_event_parse_caps(event, &caps);
    apply_gstreamer_stereo_crop_caps(plugin, caps);
  }
  return GST_PAD_PROBE_OK;
}

void apply_gstreamer_stereo_crop(Plugin* plugin) {
  if (plugin->video_crop == nullptr) {
    return;
  }
  GstPad* sink_pad = gst_element_get_static_pad(plugin->video_crop, "sink");
  if (sink_pad == nullptr) {
    return;
  }
  GstCaps* caps = gst_pad_get_current_caps(sink_pad);
  if (caps != nullptr) {
    apply_gstreamer_stereo_crop_caps(plugin, caps);
    gst_caps_unref(caps);
  }
  gst_object_unref(sink_pad);
}

void apply_vlc_video_properties(Plugin* plugin) {
  if (plugin->vlc_player == nullptr) {
    return;
  }
  const bool enabled = plugin->brightness != 0 || plugin->contrast != 0 ||
                       plugin->saturation != 0 || plugin->hue != 0;
  libvlc_video_set_adjust_int(plugin->vlc_player, libvlc_adjust_Enable,
                              enabled ? 1 : 0);
  if (!enabled) {
    return;
  }
  libvlc_video_set_adjust_float(
      plugin->vlc_player, libvlc_adjust_Brightness,
      static_cast<float>(1.0 + plugin->brightness / 100.0));
  libvlc_video_set_adjust_float(
      plugin->vlc_player, libvlc_adjust_Contrast,
      static_cast<float>(1.0 + plugin->contrast / 100.0));
  libvlc_video_set_adjust_float(
      plugin->vlc_player, libvlc_adjust_Saturation,
      static_cast<float>(1.0 + plugin->saturation / 100.0));
  libvlc_video_set_adjust_float(
      plugin->vlc_player, libvlc_adjust_Hue,
      static_cast<float>(plugin->hue + 180.0));
}

void on_gstreamer_source_setup(GstElement* playbin,
                               GstElement* source,
                               gpointer user_data) {
  static_cast<void>(playbin);
  auto* plugin = static_cast<Plugin*>(user_data);
  if (plugin->source_device.empty()) {
    return;
  }
  GParamSpec* device_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(source), "device");
  if (device_property != nullptr &&
      (device_property->flags & G_PARAM_WRITABLE) != 0 &&
      G_PARAM_SPEC_VALUE_TYPE(device_property) == G_TYPE_STRING) {
    g_object_set(source, "device", plugin->source_device.c_str(), nullptr);
  }
}

gboolean on_gstreamer_bus_message(GstBus* bus,
                                 GstMessage* message,
                                 gpointer user_data) {
  static_cast<void>(bus);
  auto* plugin = static_cast<Plugin*>(user_data);
  switch (GST_MESSAGE_TYPE(message)) {
    case GST_MESSAGE_STREAM_START: {
      std::lock_guard<std::mutex> lock(plugin->transition_mutex);
      if (plugin->transition_armed) {
        plugin->transition_armed = false;
        plugin->pending_next_uri.clear();
        ++plugin->transition_count;
      }
      break;
    }
    case GST_MESSAGE_TOC:
      {
        GstToc* toc = nullptr;
        gst_message_parse_toc(message, &toc, nullptr);
        if (toc != nullptr) {
          plugin->chapter_starts.clear();
          append_chapter_starts(gst_toc_get_entries(toc),
                                &plugin->chapter_starts);
          std::sort(plugin->chapter_starts.begin(),
                    plugin->chapter_starts.end());
          gst_toc_unref(toc);
        }
      }
      break;
    case GST_MESSAGE_EOS:
      plugin->completed = true;
      break;
    case GST_MESSAGE_ERROR: {
      GError* error = nullptr;
      gchar* debug = nullptr;
      gst_message_parse_error(message, &error, &debug);
      plugin->error = error == nullptr ? "GStreamer playback failed."
                                       : error->message;
      g_clear_error(&error);
      g_free(debug);
      break;
    }
    default:
      break;
  }
  return G_SOURCE_CONTINUE;
}

GstFlowReturn on_gstreamer_new_sample(GstAppSink* sink, gpointer user_data) {
  auto* plugin = static_cast<Plugin*>(user_data);
  GstSample* sample = gst_app_sink_pull_sample(sink);
  if (sample == nullptr) {
    return GST_FLOW_EOS;
  }

  GstCaps* caps = gst_sample_get_caps(sample);
  GstBuffer* buffer = gst_sample_get_buffer(sample);
  GstVideoInfo info;
  GstVideoFrame frame;
  if (caps == nullptr || buffer == nullptr ||
      !gst_video_info_from_caps(&info, caps) ||
      !gst_video_frame_map(&frame, &info, buffer, GST_MAP_READ)) {
    gst_sample_unref(sample);
    return GST_FLOW_ERROR;
  }

  const auto width = static_cast<uint32_t>(GST_VIDEO_FRAME_WIDTH(&frame));
  const auto height = static_cast<uint32_t>(GST_VIDEO_FRAME_HEIGHT(&frame));
  const auto* source =
      static_cast<const uint8_t*>(GST_VIDEO_FRAME_PLANE_DATA(&frame, 0));
  const auto stride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 0);
  std::vector<uint8_t> pixels(static_cast<size_t>(width) * height * 4);
  for (uint32_t row = 0; row < height; ++row) {
    std::memcpy(pixels.data() + static_cast<size_t>(row) * width * 4,
                source + static_cast<ptrdiff_t>(row) * stride,
                static_cast<size_t>(width) * 4);
  }

  gst_video_frame_unmap(&frame);
  gst_sample_unref(sample);
  publish_frame(plugin, std::move(pixels), width, height);
  return GST_FLOW_OK;
}

gboolean initialize_gstreamer(Plugin* plugin, std::string* error) {
  static gsize initialized = 0;
  if (g_once_init_enter(&initialized)) {
    gst_init(nullptr, nullptr);
    g_once_init_leave(&initialized, 1);
  }

  GstElement* audio_sink = nullptr;
  if (!plugin->gstreamer_audio_output_device.empty()) {
    GstDevice* device = find_gstreamer_audio_device(
        plugin->gstreamer_audio_output_device, "Audio/Sink", error);
    if (device == nullptr) return FALSE;
    audio_sink = gst_device_create_element(device, "rein-player-audio-output");
    gst_object_unref(device);
    if (audio_sink == nullptr) {
      *error = "The selected GStreamer audio output could not be created.";
      return FALSE;
    }
  }

  GstElement* pipeline = gst_element_factory_make("playbin", nullptr);
  const char* sink_factory = "appsink";
  if (plugin->gstreamer_video_sink == "glimagesink") {
    sink_factory = "glimagesink";
  } else if (plugin->gstreamer_video_sink == "vulkansink") {
    sink_factory = "vulkansink";
  }
  GstElement* sink = gst_element_factory_make(sink_factory, nullptr);
  GstElement* video_filter = gst_bin_new("rein-player-video-filter");
  GstElement* video_balance =
      gst_element_factory_make("videobalance", nullptr);
  GstElement* gamma = gst_element_factory_make("gamma", nullptr);
  GstElement* pre_blur_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* gaussian_blur =
      gst_element_factory_make("gaussianblur", nullptr);
  GstElement* post_blur_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* gl_upload = nullptr;
  GstElement* gl_color_convert = nullptr;
  std::vector<GstElement*> gl_shaders;
  GstElement* gl_download = nullptr;
  GstElement* post_shader_convert = nullptr;
  GstElement* post_resize_gl_upload = nullptr;
  GstElement* post_resize_gl_color_convert = nullptr;
  std::vector<GstElement*> post_resize_gl_shaders;
  GstElement* post_resize_gl_download = nullptr;
  GstElement* post_resize_shader_convert = nullptr;
  const bool shader_enabled = plugin->gstreamer_video_shader != "off";
  std::vector<std::string> shader_fragments;
  const auto post_resize_shader_fragments =
      plugin->gstreamer_video_post_resize_shader_fragments;
  const bool post_resize_shader_enabled =
      !post_resize_shader_fragments.empty();
  if (plugin->gstreamer_video_shader == "stack") {
    shader_fragments = plugin->gstreamer_video_shader_fragments;
  } else if (plugin->gstreamer_video_shader == "custom") {
    shader_fragments.push_back(plugin->gstreamer_video_shader_fragment);
  } else if (plugin->gstreamer_video_shader == "grayscale") {
    shader_fragments.push_back(
        "precision mediump float;\n"
        "varying vec2 v_texcoord; uniform sampler2D tex;\n"
        "void main(){ vec4 c=texture2D(tex,v_texcoord); "
        "float y=dot(c.rgb,vec3(0.2126,0.7152,0.0722)); "
        "gl_FragColor=vec4(vec3(y),c.a); }");
  } else if (plugin->gstreamer_video_shader == "invert") {
    shader_fragments.push_back(
        "precision mediump float;\n"
        "varying vec2 v_texcoord; uniform sampler2D tex;\n"
        "void main(){ vec4 c=texture2D(tex,v_texcoord); "
        "gl_FragColor=vec4(vec3(1.0)-c.rgb,c.a); }");
  }
  if (shader_enabled) {
    gl_upload = gst_element_factory_make("glupload", nullptr);
    gl_color_convert = gst_element_factory_make("glcolorconvert", nullptr);
    for (size_t index = 0; index < shader_fragments.size(); ++index) {
      gl_shaders.push_back(gst_element_factory_make("glshader", nullptr));
    }
    gl_download = gst_element_factory_make("gldownload", nullptr);
    post_shader_convert = gst_element_factory_make("videoconvert", nullptr);
  }
  if (post_resize_shader_enabled) {
    post_resize_gl_upload = gst_element_factory_make("glupload", nullptr);
    post_resize_gl_color_convert =
        gst_element_factory_make("glcolorconvert", nullptr);
    for (size_t index = 0; index < post_resize_shader_fragments.size(); ++index) {
      post_resize_gl_shaders.push_back(
          gst_element_factory_make("glshader", nullptr));
    }
    post_resize_gl_download = gst_element_factory_make("gldownload", nullptr);
    post_resize_shader_convert =
        gst_element_factory_make("videoconvert", nullptr);
  }
  GstElement* video_crop = gst_element_factory_make("videocrop", nullptr);
  GstElement* aspect_crop =
      gst_element_factory_make("aspectratiocrop", nullptr);
  GstElement* video_flip = gst_element_factory_make("videoflip", nullptr);
  GstElement* deinterlace = gst_element_factory_make("deinterlace", nullptr);
  GstElement* video_scale = gst_element_factory_make("videoscale", nullptr);
  GstElement* video_resize_capsfilter =
      gst_element_factory_make("capsfilter", nullptr);
  if (pipeline == nullptr || sink == nullptr || video_filter == nullptr ||
      video_balance == nullptr || aspect_crop == nullptr ||
      gamma == nullptr || pre_blur_convert == nullptr ||
      gaussian_blur == nullptr || post_blur_convert == nullptr ||
      video_crop == nullptr ||
      video_flip == nullptr ||
      deinterlace == nullptr || video_scale == nullptr ||
      video_resize_capsfilter == nullptr ||
      (shader_enabled &&
       (gl_upload == nullptr || gl_color_convert == nullptr ||
        gl_shaders.empty() ||
        std::any_of(gl_shaders.begin(), gl_shaders.end(),
                    [](GstElement* shader) { return shader == nullptr; }) ||
        gl_download == nullptr || post_shader_convert == nullptr)) ||
      (post_resize_shader_enabled &&
       (post_resize_gl_upload == nullptr ||
        post_resize_gl_color_convert == nullptr ||
        post_resize_gl_shaders.empty() ||
        std::any_of(post_resize_gl_shaders.begin(),
                    post_resize_gl_shaders.end(),
                    [](GstElement* shader) { return shader == nullptr; }) ||
        post_resize_gl_download == nullptr ||
        post_resize_shader_convert == nullptr))) {
    if (audio_sink != nullptr) {
      gst_object_unref(audio_sink);
    }
    if (pipeline != nullptr) {
      gst_object_unref(pipeline);
    }
    if (sink != nullptr) {
      gst_object_unref(sink);
    }
    if (video_balance != nullptr) {
      gst_object_unref(video_balance);
    }
    if (gamma != nullptr) {
      gst_object_unref(gamma);
    }
    if (pre_blur_convert != nullptr) {
      gst_object_unref(pre_blur_convert);
    }
    if (gaussian_blur != nullptr) {
      gst_object_unref(gaussian_blur);
    }
    if (post_blur_convert != nullptr) {
      gst_object_unref(post_blur_convert);
    }
    if (video_crop != nullptr) {
      gst_object_unref(video_crop);
    }
    if (aspect_crop != nullptr) {
      gst_object_unref(aspect_crop);
    }
    if (video_flip != nullptr) {
      gst_object_unref(video_flip);
    }
    if (deinterlace != nullptr) {
      gst_object_unref(deinterlace);
    }
    if (video_scale != nullptr) {
      gst_object_unref(video_scale);
    }
    if (video_resize_capsfilter != nullptr) {
      gst_object_unref(video_resize_capsfilter);
    }
    if (gl_upload != nullptr) {
      gst_object_unref(gl_upload);
    }
    if (gl_color_convert != nullptr) {
      gst_object_unref(gl_color_convert);
    }
    for (GstElement* shader : gl_shaders) {
      if (shader != nullptr) {
        gst_object_unref(shader);
      }
    }
    if (gl_download != nullptr) {
      gst_object_unref(gl_download);
    }
    if (post_shader_convert != nullptr) {
      gst_object_unref(post_shader_convert);
    }
    if (post_resize_gl_upload != nullptr) {
      gst_object_unref(post_resize_gl_upload);
    }
    if (post_resize_gl_color_convert != nullptr) {
      gst_object_unref(post_resize_gl_color_convert);
    }
    for (GstElement* shader : post_resize_gl_shaders) {
      if (shader != nullptr) {
        gst_object_unref(shader);
      }
    }
    if (post_resize_gl_download != nullptr) {
      gst_object_unref(post_resize_gl_download);
    }
    if (post_resize_shader_convert != nullptr) {
      gst_object_unref(post_resize_shader_convert);
    }
    if (video_filter != nullptr) {
      gst_object_unref(video_filter);
    }
    *error = std::string("GStreamer playbin, ") + sink_factory +
             ", videobalance, gamma, gaussianblur, videoconvert, "
             "videocrop, aspectratiocrop, videoflip, deinterlace, videoscale, "
             "capsfilter, or "
             "required OpenGL shader plugin is unavailable.";
    return FALSE;
  }

  g_object_set(video_scale, "add-borders", TRUE, nullptr);
  gst_bin_add_many(GST_BIN(video_filter), video_balance, gamma,
                   pre_blur_convert, gaussian_blur, post_blur_convert,
                   video_crop, aspect_crop, video_flip, deinterlace,
                   video_scale, video_resize_capsfilter, nullptr);
  gboolean filter_linked = FALSE;
  if (!shader_enabled) {
    filter_linked =
        gst_element_link_many(video_balance, gamma, pre_blur_convert,
                              gaussian_blur, post_blur_convert, video_crop,
                              aspect_crop, video_flip, deinterlace, video_scale,
                              video_resize_capsfilter, nullptr);
  } else {
    gst_bin_add_many(GST_BIN(video_filter), gl_upload, gl_color_convert,
                     nullptr);
    for (size_t index = 0; index < gl_shaders.size(); ++index) {
      g_object_set(gl_shaders[index], "fragment",
                   shader_fragments[index].c_str(), nullptr);
      gst_bin_add(GST_BIN(video_filter), gl_shaders[index]);
    }
    gst_bin_add_many(GST_BIN(video_filter), gl_download, post_shader_convert,
                     nullptr);
    filter_linked =
        gst_element_link_many(video_balance, gamma, pre_blur_convert,
                              gaussian_blur, post_blur_convert, gl_upload,
                              gl_color_convert, nullptr);
    GstElement* previous_shader = gl_color_convert;
    for (GstElement* shader : gl_shaders) {
      filter_linked = filter_linked && gst_element_link(previous_shader, shader);
      previous_shader = shader;
    }
    filter_linked =
        filter_linked &&
        gst_element_link_many(previous_shader, gl_download,
                              post_shader_convert, video_crop, aspect_crop,
                              video_flip, deinterlace, video_scale,
                              video_resize_capsfilter, nullptr);
  }
  if (post_resize_shader_enabled) {
    gst_bin_add_many(GST_BIN(video_filter), post_resize_gl_upload,
                     post_resize_gl_color_convert, nullptr);
    for (size_t index = 0; index < post_resize_gl_shaders.size(); ++index) {
      g_object_set(post_resize_gl_shaders[index], "fragment",
                   post_resize_shader_fragments[index].c_str(), nullptr);
      gst_bin_add(GST_BIN(video_filter), post_resize_gl_shaders[index]);
    }
    gst_bin_add_many(GST_BIN(video_filter), post_resize_gl_download,
                     post_resize_shader_convert, nullptr);
    filter_linked =
        filter_linked &&
        gst_element_link_many(video_resize_capsfilter, post_resize_gl_upload,
                              post_resize_gl_color_convert, nullptr);
    GstElement* previous_shader = post_resize_gl_color_convert;
    for (GstElement* shader : post_resize_gl_shaders) {
      filter_linked = filter_linked && gst_element_link(previous_shader, shader);
      previous_shader = shader;
    }
    filter_linked =
        filter_linked &&
        gst_element_link_many(previous_shader, post_resize_gl_download,
                              post_resize_shader_convert, nullptr);
  }
  if (!filter_linked) {
    if (audio_sink != nullptr) {
      gst_object_unref(audio_sink);
    }
    gst_object_unref(pipeline);
    gst_object_unref(sink);
    gst_object_unref(video_filter);
    *error = "Could not link the GStreamer video filter chain.";
    return FALSE;
  }

  if (g_strcmp0(sink_factory, "appsink") == 0) {
    GstCaps* caps = gst_caps_new_simple(
        "video/x-raw", "format", G_TYPE_STRING, "RGBA", nullptr);
    gst_app_sink_set_caps(GST_APP_SINK(sink), caps);
    gst_caps_unref(caps);
    gst_app_sink_set_max_buffers(GST_APP_SINK(sink), 2);
    gst_app_sink_set_drop(GST_APP_SINK(sink), TRUE);
    g_object_set(sink, "sync", TRUE, nullptr);
  } else {
    if (!GST_IS_VIDEO_OVERLAY(sink)) {
      if (audio_sink != nullptr) {
        gst_object_unref(audio_sink);
      }
      gst_object_unref(pipeline);
      gst_object_unref(sink);
      gst_object_unref(video_filter);
      *error = std::string("The GStreamer ") + sink_factory +
               " plugin does not support embedding in the player window.";
      return FALSE;
    }
    const guintptr handle = get_gstreamer_overlay_handle(plugin);
    if (handle == 0) {
      if (audio_sink != nullptr) {
        gst_object_unref(audio_sink);
      }
      gst_object_unref(pipeline);
      gst_object_unref(sink);
      gst_object_unref(video_filter);
      *error = "The selected GStreamer sink cannot attach to this display.";
      return FALSE;
    }
    gst_video_overlay_set_window_handle(GST_VIDEO_OVERLAY(sink), handle);
    gst_video_overlay_handle_events(GST_VIDEO_OVERLAY(sink), FALSE);
  }
  plugin->video_sink = sink;
  plugin->video_balance = video_balance;
  plugin->gaussian_blur = gaussian_blur;
  plugin->video_crop = video_crop;
  plugin->gamma = gamma;
  plugin->aspect_crop = aspect_crop;
  plugin->video_flip = video_flip;
  plugin->deinterlace = deinterlace;
  plugin->video_filter = video_filter;
  {
    std::lock_guard<std::mutex> lock(plugin->video_resize_mutex);
    plugin->video_scale = video_scale;
    plugin->video_resize_capsfilter = video_resize_capsfilter;
  }
  apply_gstreamer_video_properties(plugin);
  apply_gstreamer_video_gamma(plugin);
  apply_gstreamer_video_geometry(plugin);
  GstPad* video_crop_sink =
      gst_element_get_static_pad(video_crop, "sink");
  if (video_crop_sink != nullptr) {
    gst_pad_add_probe(video_crop_sink, GST_PAD_PROBE_TYPE_EVENT_DOWNSTREAM,
                      on_video_crop_caps, plugin, nullptr);
    gst_object_unref(video_crop_sink);
  }
  GstPad* video_scale_sink =
      gst_element_get_static_pad(video_scale, "sink");
  if (video_scale_sink != nullptr) {
    gst_pad_add_probe(video_scale_sink, GST_PAD_PROBE_TYPE_EVENT_DOWNSTREAM,
                      on_video_resize_caps, plugin, nullptr);
    gst_object_unref(video_scale_sink);
  }

  if (g_strcmp0(sink_factory, "appsink") == 0) {
    GstAppSinkCallbacks callbacks = {};
    callbacks.new_sample = on_gstreamer_new_sample;
    gst_app_sink_set_callbacks(GST_APP_SINK(sink), &callbacks, plugin,
                               nullptr);
  }
  g_object_set(pipeline, "video-sink", sink, nullptr);
  g_object_set(pipeline, "video-filter", video_filter, nullptr);
  if (audio_sink != nullptr) {
    g_object_set(pipeline, "audio-sink", audio_sink, nullptr);
    gst_object_unref(audio_sink);
  }
  g_signal_connect(pipeline, "source-setup",
                   G_CALLBACK(on_gstreamer_source_setup), plugin);
  plugin->about_to_finish_handler =
      g_signal_connect(pipeline, "about-to-finish",
                       G_CALLBACK(on_gstreamer_about_to_finish), plugin);
  gst_object_unref(sink);
  gst_object_unref(video_filter);

  GstBus* bus = gst_element_get_bus(pipeline);
  plugin->bus_watch_id =
      gst_bus_add_watch(bus, on_gstreamer_bus_message, plugin);
  gst_object_unref(bus);
  plugin->pipeline = pipeline;
  plugin->active_gstreamer_audio_output_device =
      plugin->gstreamer_audio_output_device;
  if (!configure_gstreamer_audio_equalizer(plugin, pipeline, error)) {
    destroy_gstreamer_pipeline(plugin);
    return FALSE;
  }
  return TRUE;
}

bool parse_media_uri(const gchar* location, gchar** uri, std::string* error) {
  if (location == nullptr || *location == '\0') {
    *error = "A media location is required.";
    return false;
  }
  gchar* scheme = g_uri_parse_scheme(location);
  if (scheme != nullptr) {
    *uri = g_strdup(location);
    g_free(scheme);
    return true;
  }

  GError* conversion_error = nullptr;
  *uri = g_filename_to_uri(location, nullptr, &conversion_error);
  if (*uri == nullptr) {
    *error = conversion_error == nullptr ? "Invalid media path."
                                         : conversion_error->message;
    g_clear_error(&conversion_error);
    return false;
  }
  return true;
}

GstStateChangeReturn open_gstreamer_media(Plugin* plugin,
                                          const gchar* location,
                                          std::string* error) {
  if (plugin->pipeline != nullptr &&
      plugin->active_gstreamer_audio_output_device !=
          plugin->gstreamer_audio_output_device) {
    destroy_gstreamer_pipeline(plugin);
  }
  if (plugin->pipeline == nullptr &&
      !initialize_gstreamer(plugin, error)) {
    return GST_STATE_CHANGE_FAILURE;
  }
  gchar* uri = nullptr;
  if (!parse_media_uri(location, &uri, error)) {
    return GST_STATE_CHANGE_FAILURE;
  }
  plugin->completed = false;
  plugin->error.clear();
  plugin->chapter_starts.clear();
  g_object_set(plugin->pipeline, "uri", uri, nullptr);
  g_free(uri);
  const auto result =
      gst_element_set_state(plugin->pipeline, GST_STATE_PAUSED);
  if (result == GST_STATE_CHANGE_FAILURE) {
    *error = "GStreamer could not open the requested media.";
  }
  return result;
}

bool create_live_screen_capture_pipeline(Plugin* plugin,
                                         int pipewire_fd,
                                         guint node_id,
                                         int frame_rate,
                                         double smoothing_sigma,
                                         std::string* error) {
  if (!gst_is_initialized()) {
    gst_init(nullptr, nullptr);
  }

  GstElement* pipeline = gst_pipeline_new("rein-player-screen-capture");
  GstElement* source = gst_element_factory_make("pipewiresrc", nullptr);
  GstElement* rate = gst_element_factory_make("videorate", nullptr);
  GstElement* convert = gst_element_factory_make("videoconvert", nullptr);
  GstElement* gaussian_blur =
      smoothing_sigma > 0.0
          ? gst_element_factory_make("gaussianblur", nullptr)
          : nullptr;
  GstElement* post_blur_convert =
      smoothing_sigma > 0.0
          ? gst_element_factory_make("videoconvert", nullptr)
          : nullptr;
  GstElement* caps_filter = gst_element_factory_make("capsfilter", nullptr);
  GstElement* sink = gst_element_factory_make("appsink", nullptr);
  if (pipeline == nullptr || source == nullptr || rate == nullptr ||
      convert == nullptr || caps_filter == nullptr || sink == nullptr ||
      (smoothing_sigma > 0.0 &&
       (gaussian_blur == nullptr || post_blur_convert == nullptr))) {
    if (pipeline != nullptr) gst_object_unref(pipeline);
    if (source != nullptr) gst_object_unref(source);
    if (rate != nullptr) gst_object_unref(rate);
    if (convert != nullptr) gst_object_unref(convert);
    if (gaussian_blur != nullptr) gst_object_unref(gaussian_blur);
    if (post_blur_convert != nullptr) gst_object_unref(post_blur_convert);
    if (caps_filter != nullptr) gst_object_unref(caps_filter);
    if (sink != nullptr) gst_object_unref(sink);
    *error =
        smoothing_sigma > 0.0 && gaussian_blur == nullptr
            ? "Live screen smoothing requires the GStreamer gaussianblur "
              "element (apt package gstreamer1.0-plugins-bad)."
            : "Live screen capture requires GStreamer PipeWire and video "
              "rate elements (apt packages gstreamer1.0-pipewire and "
              "gstreamer1.0-plugins-base).";
    return false;
  }

  GParamSpec* fd_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(source), "fd");
  GParamSpec* path_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(source), "path");
  if (fd_property == nullptr || path_property == nullptr ||
      G_PARAM_SPEC_VALUE_TYPE(fd_property) != G_TYPE_INT ||
      G_PARAM_SPEC_VALUE_TYPE(path_property) != G_TYPE_STRING) {
    gst_object_unref(pipeline);
    gst_object_unref(source);
    gst_object_unref(rate);
    gst_object_unref(convert);
    if (gaussian_blur != nullptr) gst_object_unref(gaussian_blur);
    if (post_blur_convert != nullptr) gst_object_unref(post_blur_convert);
    gst_object_unref(caps_filter);
    gst_object_unref(sink);
    *error = "The installed GStreamer PipeWire source does not support "
             "portal-provided streams.";
    return false;
  }

  const int source_fd = dup(pipewire_fd);
  if (source_fd < 0) {
    gst_object_unref(pipeline);
    gst_object_unref(source);
    gst_object_unref(rate);
    gst_object_unref(convert);
    if (gaussian_blur != nullptr) gst_object_unref(gaussian_blur);
    if (post_blur_convert != nullptr) gst_object_unref(post_blur_convert);
    gst_object_unref(caps_filter);
    gst_object_unref(sink);
    *error = "Could not duplicate the desktop portal PipeWire connection.";
    return false;
  }

  const std::string node_path = std::to_string(node_id);
  g_object_set(source, "fd", source_fd, "path", node_path.c_str(),
               "do-timestamp", TRUE, nullptr);
  g_object_set(rate, "drop-only", TRUE, nullptr);
  if (gaussian_blur != nullptr) {
    g_object_set(gaussian_blur, "sigma", smoothing_sigma, nullptr);
  }
  GstCaps* caps = gst_caps_new_simple(
      "video/x-raw", "format", G_TYPE_STRING, "RGBA", "framerate",
      GST_TYPE_FRACTION, frame_rate, 1, nullptr);
  g_object_set(caps_filter, "caps", caps, nullptr);
  gst_app_sink_set_caps(GST_APP_SINK(sink), caps);
  gst_caps_unref(caps);
  gst_app_sink_set_max_buffers(GST_APP_SINK(sink), 2);
  gst_app_sink_set_drop(GST_APP_SINK(sink), TRUE);
  g_object_set(sink, "sync", FALSE, nullptr);

  if (gaussian_blur != nullptr) {
    gst_bin_add_many(GST_BIN(pipeline), source, rate, convert, gaussian_blur,
                     post_blur_convert, caps_filter, sink, nullptr);
  } else {
    gst_bin_add_many(GST_BIN(pipeline), source, rate, convert, caps_filter,
                     sink, nullptr);
  }
  const gboolean linked =
      gaussian_blur != nullptr
          ? gst_element_link_many(source, rate, convert, gaussian_blur,
                                  post_blur_convert, caps_filter, sink, nullptr)
          : gst_element_link_many(source, rate, convert, caps_filter, sink,
                                  nullptr);
  if (!linked) {
    gst_object_unref(pipeline);
    *error = "Could not link the PipeWire screen capture pipeline.";
    return false;
  }

  GstAppSinkCallbacks callbacks = {};
  callbacks.new_sample = on_gstreamer_new_sample;
  gst_app_sink_set_callbacks(GST_APP_SINK(sink), &callbacks, plugin, nullptr);

  GstBus* bus = gst_element_get_bus(pipeline);
  plugin->bus_watch_id =
      gst_bus_add_watch(bus, on_gstreamer_bus_message, plugin);
  gst_object_unref(bus);
  plugin->pipeline = pipeline;
  plugin->video_sink = sink;
  plugin->aspect_crop = nullptr;
  plugin->video_balance = nullptr;
  plugin->gaussian_blur = nullptr;
  plugin->gamma = nullptr;
  plugin->video_crop = nullptr;
  plugin->video_flip = nullptr;
  plugin->deinterlace = nullptr;
  plugin->video_filter = nullptr;
  plugin->about_to_finish_handler = 0;
  plugin->chapter_starts.clear();
  plugin->completed = false;
  plugin->error.clear();

  if (gst_element_set_state(pipeline, GST_STATE_PAUSED) ==
      GST_STATE_CHANGE_FAILURE) {
    *error = "The desktop portal PipeWire stream could not be opened.";
    destroy_gstreamer_pipeline(plugin);
    return false;
  }
  plugin->live_screen_capture = true;
  return true;
}

GstPad* request_gstreamer_pad(GstElement* element, const gchar* template_name) {
#if GST_CHECK_VERSION(1, 20, 0)
  return gst_element_request_pad_simple(element, template_name);
#else
  return gst_element_get_request_pad(element, template_name);
#endif
}

bool create_live_screen_split_capture_pipeline(
    Plugin* plugin, int pipewire_fd, guint node_id, int frame_rate,
    double smoothing_sigma, int display_width, int display_height,
    std::string* error) {
  if (display_width <= 0 || display_height <= 0) {
    *error = "Live split capture requires valid monitor dimensions.";
    return false;
  }
  if (!gst_is_initialized()) {
    gst_init(nullptr, nullptr);
  }

  GstElement* pipeline = gst_pipeline_new("rein-player-live-split-capture");
  GstElement* source = gst_element_factory_make("pipewiresrc", nullptr);
  GstElement* rate = gst_element_factory_make("videorate", nullptr);
  GstElement* source_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* gaussian_blur =
      smoothing_sigma > 0.0 ? gst_element_factory_make("gaussianblur", nullptr)
                            : nullptr;
  GstElement* post_blur_convert =
      smoothing_sigma > 0.0 ? gst_element_factory_make("videoconvert", nullptr)
                            : nullptr;
  GstElement* tee = gst_element_factory_make("tee", nullptr);
  GstElement* left_queue = gst_element_factory_make("queue", nullptr);
  GstElement* left_crop = gst_element_factory_make("videocrop", nullptr);
  GstElement* left_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* left_scale = gst_element_factory_make("videoscale", nullptr);
  GstElement* left_caps_filter =
      gst_element_factory_make("capsfilter", nullptr);
  GstElement* right_queue = gst_element_factory_make("queue", nullptr);
  GstElement* right_crop = gst_element_factory_make("videocrop", nullptr);
  GstElement* right_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* right_scale = gst_element_factory_make("videoscale", nullptr);
  GstElement* right_caps_filter =
      gst_element_factory_make("capsfilter", nullptr);
  GstElement* compositor = gst_element_factory_make("compositor", nullptr);
  GstElement* output_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* output_caps_filter =
      gst_element_factory_make("capsfilter", nullptr);
  GstElement* sink = gst_element_factory_make("appsink", nullptr);

  std::vector<GstElement*> elements = {
      pipeline, source, rate, source_convert, gaussian_blur,
      post_blur_convert, tee, left_queue, left_crop, left_convert,
      left_scale, left_caps_filter, right_queue, right_crop, right_convert,
      right_scale, right_caps_filter, compositor, output_convert,
      output_caps_filter, sink,
  };
  const bool required =
      pipeline != nullptr && source != nullptr && rate != nullptr &&
      source_convert != nullptr && tee != nullptr &&
      left_queue != nullptr && left_crop != nullptr &&
      left_convert != nullptr && left_scale != nullptr &&
      left_caps_filter != nullptr && right_queue != nullptr &&
      right_crop != nullptr && right_convert != nullptr &&
      right_scale != nullptr && right_caps_filter != nullptr &&
      compositor != nullptr && output_convert != nullptr &&
      output_caps_filter != nullptr && sink != nullptr &&
      (smoothing_sigma == 0.0 ||
       (gaussian_blur != nullptr && post_blur_convert != nullptr));
  if (!required) {
    for (GstElement* element : elements) {
      if (element != nullptr) gst_object_unref(element);
    }
    *error =
        smoothing_sigma > 0.0 && gaussian_blur == nullptr
            ? "Live split capture smoothing requires GStreamer gaussianblur."
            : "Live split capture requires GStreamer PipeWire, compositor, "
              "crop, scale, and video-rate elements.";
    return false;
  }

  GParamSpec* fd_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(source), "fd");
  GParamSpec* path_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(source), "path");
  if (fd_property == nullptr || path_property == nullptr ||
      G_PARAM_SPEC_VALUE_TYPE(fd_property) != G_TYPE_INT ||
      G_PARAM_SPEC_VALUE_TYPE(path_property) != G_TYPE_STRING) {
    for (GstElement* element : elements) {
      if (element != nullptr) gst_object_unref(element);
    }
    *error =
        "The installed GStreamer PipeWire source does not support portal "
        "streams.";
    return false;
  }

  const int source_fd = dup(pipewire_fd);
  if (source_fd < 0) {
    for (GstElement* element : elements) {
      if (element != nullptr) gst_object_unref(element);
    }
    *error = "Could not duplicate the desktop portal PipeWire connection.";
    return false;
  }
  g_object_set(source, "fd", source_fd, "path",
               std::to_string(node_id).c_str(), "do-timestamp", TRUE, nullptr);
  g_object_set(rate, "drop-only", TRUE, nullptr);
  if (gaussian_blur != nullptr) {
    g_object_set(gaussian_blur, "sigma", smoothing_sigma, nullptr);
  }

  const int left_width = display_width / 2;
  const int right_width = display_width - left_width;
  g_object_set(left_crop, "left", 0, "right", display_width - left_width,
               "top", 0, "bottom", 0, nullptr);
  g_object_set(right_crop, "left", left_width, "right", 0, "top", 0,
               "bottom", 0, nullptr);

  auto make_caps = [frame_rate](int width, int height) {
    return gst_caps_new_simple("video/x-raw", "format", G_TYPE_STRING, "RGBA",
                               "width", G_TYPE_INT, width, "height", G_TYPE_INT,
                               height, "framerate", GST_TYPE_FRACTION,
                               frame_rate, 1, nullptr);
  };
  GstCaps* frame_caps = make_caps(left_width, display_height);
  GstCaps* right_caps = make_caps(right_width, display_height);
  GstCaps* output_caps = make_caps(display_width, display_height);
  g_object_set(left_caps_filter, "caps", frame_caps, nullptr);
  g_object_set(right_caps_filter, "caps", right_caps, nullptr);
  g_object_set(output_caps_filter, "caps", output_caps, nullptr);
  gst_app_sink_set_caps(GST_APP_SINK(sink), output_caps);
  gst_caps_unref(frame_caps);
  gst_caps_unref(right_caps);
  gst_caps_unref(output_caps);
  gst_app_sink_set_max_buffers(GST_APP_SINK(sink), 2);
  gst_app_sink_set_drop(GST_APP_SINK(sink), TRUE);
  g_object_set(sink, "sync", FALSE, nullptr);

  if (gaussian_blur != nullptr) {
    gst_bin_add_many(GST_BIN(pipeline), source, rate, source_convert,
                     gaussian_blur, post_blur_convert, tee, left_queue,
                     left_crop, left_convert, left_scale, left_caps_filter,
                     right_queue, right_crop, right_convert, right_scale,
                     right_caps_filter, compositor, output_convert,
                     output_caps_filter, sink, nullptr);
  } else {
    gst_bin_add_many(GST_BIN(pipeline), source, rate, source_convert, tee,
                     left_queue, left_crop, left_convert, left_scale,
                     left_caps_filter, right_queue, right_crop, right_convert,
                     right_scale, right_caps_filter, compositor, output_convert,
                     output_caps_filter, sink, nullptr);
  }

  const gboolean source_linked =
      gaussian_blur != nullptr
          ? gst_element_link_many(source, rate, source_convert, gaussian_blur,
                                  post_blur_convert, tee, nullptr)
          : gst_element_link_many(source, rate, source_convert, tee, nullptr);
  const gboolean left_linked =
      gst_element_link_many(left_queue, left_crop, left_convert, left_scale,
                            left_caps_filter, nullptr);
  const gboolean right_linked =
      gst_element_link_many(right_queue, right_crop, right_convert,
                            right_scale, right_caps_filter, nullptr);
  const gboolean compositor_linked = gst_element_link_many(
      compositor, output_convert, output_caps_filter, sink, nullptr);

  GstPad* left_tee_pad = request_gstreamer_pad(tee, "src_%u");
  GstPad* right_tee_pad = request_gstreamer_pad(tee, "src_%u");
  GstPad* left_queue_pad = gst_element_get_static_pad(left_queue, "sink");
  GstPad* right_queue_pad = gst_element_get_static_pad(right_queue, "sink");
  const bool tee_linked =
      left_tee_pad != nullptr && right_tee_pad != nullptr &&
      left_queue_pad != nullptr && right_queue_pad != nullptr &&
      gst_pad_link(left_tee_pad, left_queue_pad) == GST_PAD_LINK_OK &&
      gst_pad_link(right_tee_pad, right_queue_pad) == GST_PAD_LINK_OK;

  GstPad* left_caps_pad =
      gst_element_get_static_pad(left_caps_filter, "src");
  GstPad* right_caps_pad =
      gst_element_get_static_pad(right_caps_filter, "src");
  GstPad* left_compositor_pad =
      request_gstreamer_pad(compositor, "sink_%u");
  GstPad* right_compositor_pad =
      request_gstreamer_pad(compositor, "sink_%u");
  const bool compositor_linked_pads =
      left_caps_pad != nullptr && right_caps_pad != nullptr &&
      left_compositor_pad != nullptr && right_compositor_pad != nullptr &&
      gst_pad_link(left_caps_pad, left_compositor_pad) == GST_PAD_LINK_OK &&
      gst_pad_link(right_caps_pad, right_compositor_pad) == GST_PAD_LINK_OK;
  if (left_compositor_pad != nullptr) {
    g_object_set(left_compositor_pad, "xpos", 0, "ypos", 0, "zorder", 0,
                 nullptr);
    gst_object_unref(left_compositor_pad);
  }
  if (right_compositor_pad != nullptr) {
    g_object_set(right_compositor_pad, "xpos", left_width, "ypos", 0,
                 "zorder", 1, nullptr);
    gst_object_unref(right_compositor_pad);
  }
  if (left_tee_pad != nullptr) gst_object_unref(left_tee_pad);
  if (right_tee_pad != nullptr) gst_object_unref(right_tee_pad);
  if (left_queue_pad != nullptr) gst_object_unref(left_queue_pad);
  if (right_queue_pad != nullptr) gst_object_unref(right_queue_pad);
  if (left_caps_pad != nullptr) gst_object_unref(left_caps_pad);
  if (right_caps_pad != nullptr) gst_object_unref(right_caps_pad);

  if (!source_linked || !left_linked || !right_linked ||
      !compositor_linked || !tee_linked || !compositor_linked_pads) {
    gst_object_unref(pipeline);
    *error = "Could not link the live split capture pipeline.";
    return false;
  }

  GstAppSinkCallbacks callbacks = {};
  callbacks.new_sample = on_gstreamer_new_sample;
  gst_app_sink_set_callbacks(GST_APP_SINK(sink), &callbacks, plugin, nullptr);
  GstBus* bus = gst_element_get_bus(pipeline);
  plugin->bus_watch_id =
      gst_bus_add_watch(bus, on_gstreamer_bus_message, plugin);
  gst_object_unref(bus);
  plugin->pipeline = pipeline;
  plugin->video_sink = sink;
  plugin->aspect_crop = nullptr;
  plugin->video_balance = nullptr;
  plugin->gaussian_blur = nullptr;
  plugin->gamma = nullptr;
  plugin->video_crop = nullptr;
  plugin->video_flip = nullptr;
  plugin->deinterlace = nullptr;
  plugin->video_filter = nullptr;
  plugin->about_to_finish_handler = 0;
  plugin->chapter_starts.clear();
  plugin->completed = false;
  plugin->error.clear();
  if (gst_element_set_state(pipeline, GST_STATE_PAUSED) ==
      GST_STATE_CHANGE_FAILURE) {
    *error = "The live split capture pipeline could not be opened.";
    destroy_gstreamer_pipeline(plugin);
    return false;
  }
  plugin->live_screen_capture = true;
  return true;
}

bool create_live_screen_pip_capture_pipeline(
    Plugin* plugin, int pipewire_fd, guint node_id, int frame_rate,
    double smoothing_sigma, int display_x, int display_y, int display_width,
    int display_height, const LivePipCaptureOptions& options,
    std::string* error) {
  const int64_t area1_x = static_cast<int64_t>(options.area1_x) - display_x;
  const int64_t area1_y = static_cast<int64_t>(options.area1_y) - display_y;
  const int64_t area2_x = static_cast<int64_t>(options.area2_x) - display_x;
  const int64_t area2_y = static_cast<int64_t>(options.area2_y) - display_y;
  if (display_width <= 0 || display_height <= 0 || area1_x < 0 || area1_y < 0 ||
      area2_x < 0 || area2_y < 0 ||
      area1_x > static_cast<int64_t>(display_width) - options.area1_width ||
      area1_y > static_cast<int64_t>(display_height) - options.area1_height ||
      area2_x > static_cast<int64_t>(display_width) - options.area2_width ||
      area2_y > static_cast<int64_t>(display_height) - options.area2_height) {
    *error =
        "Both live PIP areas must fit inside the selected screen. "
        "Select one monitor containing both configured areas.";
    return false;
  }
  const int local_area1_x = static_cast<int>(area1_x);
  const int local_area1_y = static_cast<int>(area1_y);
  const int local_area2_x = static_cast<int>(area2_x);
  const int local_area2_y = static_cast<int>(area2_y);

  const bool primary_is_area1 = options.primary_area == 1;
  const int primary_width =
      primary_is_area1 ? options.area1_width : options.area2_width;
  const int primary_height =
      primary_is_area1 ? options.area1_height : options.area2_height;
  const int secondary_width =
      primary_is_area1 ? options.area2_width : options.area1_width;
  const int secondary_height =
      primary_is_area1 ? options.area2_height : options.area1_height;
  const double target_limit =
      std::min(primary_width, primary_height) * options.size_percent / 100.0;
  const double scale =
      target_limit / std::max(secondary_width, secondary_height);
  const int pip_width =
      std::max(1, static_cast<int>(std::lround(secondary_width * scale)));
  const int pip_height =
      std::max(1, static_cast<int>(std::lround(secondary_height * scale)));
  const int pip_x = std::max(
      0, std::min(primary_width - pip_width,
                  static_cast<int>(std::lround(
                      primary_width * options.horizontal_position / 100.0 -
                      pip_width / 2.0))));
  const int pip_y = std::max(
      0, std::min(primary_height - pip_height,
                  static_cast<int>(std::lround(
                      primary_height * options.vertical_position / 100.0 -
                      pip_height / 2.0))));

  if (!gst_is_initialized()) {
    gst_init(nullptr, nullptr);
  }

  GstElement* pipeline = gst_pipeline_new("rein-player-live-pip-capture");
  GstElement* source = gst_element_factory_make("pipewiresrc", nullptr);
  GstElement* rate = gst_element_factory_make("videorate", nullptr);
  GstElement* source_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* gaussian_blur =
      smoothing_sigma > 0.0 ? gst_element_factory_make("gaussianblur", nullptr)
                            : nullptr;
  GstElement* post_blur_convert =
      smoothing_sigma > 0.0 ? gst_element_factory_make("videoconvert", nullptr)
                            : nullptr;
  GstElement* tee = gst_element_factory_make("tee", nullptr);
  GstElement* primary_queue = gst_element_factory_make("queue", nullptr);
  GstElement* primary_crop = gst_element_factory_make("videocrop", nullptr);
  GstElement* primary_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* primary_scale = gst_element_factory_make("videoscale", nullptr);
  GstElement* primary_caps_filter =
      gst_element_factory_make("capsfilter", nullptr);
  GstElement* secondary_queue = gst_element_factory_make("queue", nullptr);
  GstElement* secondary_crop = gst_element_factory_make("videocrop", nullptr);
  GstElement* secondary_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* secondary_scale = gst_element_factory_make("videoscale", nullptr);
  GstElement* secondary_caps_filter =
      gst_element_factory_make("capsfilter", nullptr);
  GstElement* compositor = gst_element_factory_make("compositor", nullptr);
  GstElement* output_convert =
      gst_element_factory_make("videoconvert", nullptr);
  GstElement* output_caps_filter =
      gst_element_factory_make("capsfilter", nullptr);
  GstElement* sink = gst_element_factory_make("appsink", nullptr);

  std::vector<GstElement*> elements = {
      source,
      rate,
      source_convert,
      gaussian_blur,
      post_blur_convert,
      tee,
      primary_queue,
      primary_crop,
      primary_convert,
      primary_scale,
      primary_caps_filter,
      secondary_queue,
      secondary_crop,
      secondary_convert,
      secondary_scale,
      secondary_caps_filter,
      compositor,
      output_convert,
      output_caps_filter,
      sink,
  };
  const bool has_required_elements =
      pipeline != nullptr && source != nullptr && rate != nullptr &&
      source_convert != nullptr && tee != nullptr && primary_queue != nullptr &&
      primary_crop != nullptr && primary_convert != nullptr &&
      primary_scale != nullptr && primary_caps_filter != nullptr &&
      secondary_queue != nullptr && secondary_crop != nullptr &&
      secondary_convert != nullptr && secondary_scale != nullptr &&
      secondary_caps_filter != nullptr && compositor != nullptr &&
      output_convert != nullptr && output_caps_filter != nullptr &&
      sink != nullptr &&
      (smoothing_sigma == 0.0 ||
       (gaussian_blur != nullptr && post_blur_convert != nullptr));
  if (!has_required_elements) {
    if (pipeline != nullptr) gst_object_unref(pipeline);
    for (GstElement* element : elements) {
      if (element != nullptr) gst_object_unref(element);
    }
    *error = smoothing_sigma > 0.0 && gaussian_blur == nullptr
                 ? "Live screen smoothing requires the GStreamer "
                   "gaussianblur element (apt package "
                   "gstreamer1.0-plugins-bad)."
                 : "Live PIP capture requires GStreamer PipeWire, compositor, "
                   "crop, scale, and video-rate elements (apt packages "
                   "gstreamer1.0-pipewire, gstreamer1.0-plugins-base, and "
                   "gstreamer1.0-plugins-good).";
    return false;
  }

  GParamSpec* fd_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(source), "fd");
  GParamSpec* path_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(source), "path");
  if (fd_property == nullptr || path_property == nullptr ||
      G_PARAM_SPEC_VALUE_TYPE(fd_property) != G_TYPE_INT ||
      G_PARAM_SPEC_VALUE_TYPE(path_property) != G_TYPE_STRING) {
    gst_object_unref(pipeline);
    for (GstElement* element : elements) {
      if (element != nullptr) gst_object_unref(element);
    }
    *error =
        "The installed GStreamer PipeWire source does not support "
        "portal-provided streams.";
    return false;
  }

  const int source_fd = dup(pipewire_fd);
  if (source_fd < 0) {
    gst_object_unref(pipeline);
    for (GstElement* element : elements) {
      if (element != nullptr) gst_object_unref(element);
    }
    *error = "Could not duplicate the desktop portal PipeWire connection.";
    return false;
  }

  const std::string node_path = std::to_string(node_id);
  g_object_set(source, "fd", source_fd, "path", node_path.c_str(),
               "do-timestamp", TRUE, nullptr);
  g_object_set(rate, "drop-only", TRUE, nullptr);
  if (gaussian_blur != nullptr) {
    g_object_set(gaussian_blur, "sigma", smoothing_sigma, nullptr);
  }

  const int primary_x = primary_is_area1 ? local_area1_x : local_area2_x;
  const int primary_y = primary_is_area1 ? local_area1_y : local_area2_y;
  const int secondary_x = primary_is_area1 ? local_area2_x : local_area1_x;
  const int secondary_y = primary_is_area1 ? local_area2_y : local_area1_y;
  g_object_set(primary_crop, "left", primary_x, "right",
               display_width - primary_x - primary_width, "top", primary_y,
               "bottom", display_height - primary_y - primary_height, nullptr);
  g_object_set(secondary_crop, "left", secondary_x, "right",
               display_width - secondary_x - secondary_width, "top",
               secondary_y, "bottom",
               display_height - secondary_y - secondary_height, nullptr);

  auto make_caps = [frame_rate](int width, int height) {
    return gst_caps_new_simple("video/x-raw", "format", G_TYPE_STRING, "RGBA",
                               "width", G_TYPE_INT, width, "height", G_TYPE_INT,
                               height, "framerate", GST_TYPE_FRACTION,
                               frame_rate, 1, nullptr);
  };
  GstCaps* primary_caps = make_caps(primary_width, primary_height);
  GstCaps* secondary_caps = make_caps(pip_width, pip_height);
  GstCaps* output_caps = make_caps(primary_width, primary_height);
  g_object_set(primary_caps_filter, "caps", primary_caps, nullptr);
  g_object_set(secondary_caps_filter, "caps", secondary_caps, nullptr);
  g_object_set(output_caps_filter, "caps", output_caps, nullptr);
  gst_app_sink_set_caps(GST_APP_SINK(sink), output_caps);
  gst_caps_unref(primary_caps);
  gst_caps_unref(secondary_caps);
  gst_caps_unref(output_caps);

  gst_app_sink_set_max_buffers(GST_APP_SINK(sink), 2);
  gst_app_sink_set_drop(GST_APP_SINK(sink), TRUE);
  g_object_set(sink, "sync", FALSE, nullptr);

  if (gaussian_blur != nullptr) {
    gst_bin_add_many(
        GST_BIN(pipeline), source, rate, source_convert, gaussian_blur,
        post_blur_convert, tee, primary_queue, primary_crop, primary_convert,
        primary_scale, primary_caps_filter, secondary_queue, secondary_crop,
        secondary_convert, secondary_scale, secondary_caps_filter, compositor,
        output_convert, output_caps_filter, sink, nullptr);
  } else {
    gst_bin_add_many(GST_BIN(pipeline), source, rate, source_convert, tee,
                     primary_queue, primary_crop, primary_convert,
                     primary_scale, primary_caps_filter, secondary_queue,
                     secondary_crop, secondary_convert, secondary_scale,
                     secondary_caps_filter, compositor, output_convert,
                     output_caps_filter, sink, nullptr);
  }

  const gboolean source_linked =
      gaussian_blur != nullptr
          ? gst_element_link_many(source, rate, source_convert, gaussian_blur,
                                  post_blur_convert, tee, nullptr)
          : gst_element_link_many(source, rate, source_convert, tee, nullptr);
  const gboolean primary_linked =
      gst_element_link_many(primary_queue, primary_crop, primary_convert,
                            primary_scale, primary_caps_filter, nullptr);
  const gboolean secondary_linked =
      gst_element_link_many(secondary_queue, secondary_crop, secondary_convert,
                            secondary_scale, secondary_caps_filter, nullptr);
  const gboolean compositor_linked = gst_element_link_many(
      compositor, output_convert, output_caps_filter, sink, nullptr);

  GstPad* primary_tee_pad = request_gstreamer_pad(tee, "src_%u");
  GstPad* secondary_tee_pad = request_gstreamer_pad(tee, "src_%u");
  GstPad* primary_queue_pad = gst_element_get_static_pad(primary_queue, "sink");
  GstPad* secondary_queue_pad =
      gst_element_get_static_pad(secondary_queue, "sink");
  const bool tee_links_valid =
      primary_tee_pad != nullptr && secondary_tee_pad != nullptr &&
      primary_queue_pad != nullptr && secondary_queue_pad != nullptr &&
      gst_pad_link(primary_tee_pad, primary_queue_pad) == GST_PAD_LINK_OK &&
      gst_pad_link(secondary_tee_pad, secondary_queue_pad) == GST_PAD_LINK_OK;
  if (primary_tee_pad != nullptr) gst_object_unref(primary_tee_pad);
  if (secondary_tee_pad != nullptr) gst_object_unref(secondary_tee_pad);
  if (primary_queue_pad != nullptr) gst_object_unref(primary_queue_pad);
  if (secondary_queue_pad != nullptr) gst_object_unref(secondary_queue_pad);

  GstPad* primary_compositor_pad = request_gstreamer_pad(compositor, "sink_%u");
  GstPad* secondary_compositor_pad =
      request_gstreamer_pad(compositor, "sink_%u");
  GstPad* primary_caps_pad =
      gst_element_get_static_pad(primary_caps_filter, "src");
  GstPad* secondary_caps_pad =
      gst_element_get_static_pad(secondary_caps_filter, "src");
  const bool compositor_links_valid =
      primary_compositor_pad != nullptr &&
      secondary_compositor_pad != nullptr && primary_caps_pad != nullptr &&
      secondary_caps_pad != nullptr &&
      gst_pad_link(primary_caps_pad, primary_compositor_pad) ==
          GST_PAD_LINK_OK &&
      gst_pad_link(secondary_caps_pad, secondary_compositor_pad) ==
          GST_PAD_LINK_OK;
  if (primary_caps_pad != nullptr) gst_object_unref(primary_caps_pad);
  if (secondary_caps_pad != nullptr) gst_object_unref(secondary_caps_pad);
  if (primary_compositor_pad != nullptr) {
    g_object_set(primary_compositor_pad, "xpos", 0, "ypos", 0, "zorder", 0,
                 nullptr);
    gst_object_unref(primary_compositor_pad);
  }
  if (secondary_compositor_pad != nullptr) {
    g_object_set(secondary_compositor_pad, "xpos", pip_x, "ypos", pip_y,
                 "zorder", 1, nullptr);
    gst_object_unref(secondary_compositor_pad);
  }

  if (!source_linked || !primary_linked || !secondary_linked ||
      !compositor_linked || !tee_links_valid || !compositor_links_valid) {
    gst_object_unref(pipeline);
    *error = "Could not link the live PIP GStreamer pipeline.";
    return false;
  }

  GstAppSinkCallbacks callbacks = {};
  callbacks.new_sample = on_gstreamer_new_sample;
  gst_app_sink_set_callbacks(GST_APP_SINK(sink), &callbacks, plugin, nullptr);

  GstBus* bus = gst_element_get_bus(pipeline);
  plugin->bus_watch_id =
      gst_bus_add_watch(bus, on_gstreamer_bus_message, plugin);
  gst_object_unref(bus);
  plugin->pipeline = pipeline;
  plugin->video_sink = sink;
  plugin->aspect_crop = nullptr;
  plugin->video_balance = nullptr;
  plugin->gaussian_blur = nullptr;
  plugin->gamma = nullptr;
  plugin->video_crop = nullptr;
  plugin->video_flip = nullptr;
  plugin->deinterlace = nullptr;
  plugin->video_filter = nullptr;
  plugin->about_to_finish_handler = 0;
  plugin->chapter_starts.clear();
  plugin->completed = false;
  plugin->error.clear();

  if (gst_element_set_state(pipeline, GST_STATE_PAUSED) ==
      GST_STATE_CHANGE_FAILURE) {
    *error = "The desktop portal live PIP streams could not be opened.";
    destroy_gstreamer_pipeline(plugin);
    return false;
  }
  plugin->live_screen_capture = true;
  return true;
}

std::string audio_device_identifier(GstDevice* device) {
  const gchar* device_class = gst_device_get_device_class(device);
  const gchar* display_name = gst_device_get_display_name(device);
  GstStructure* properties = gst_device_get_properties(device);
  gchar* serialized_properties =
      properties == nullptr ? nullptr : gst_structure_to_string(properties);
  const std::string identifier =
      std::string(device_class == nullptr ? "" : device_class) + "|" +
      (display_name == nullptr ? "" : display_name) + "|" +
      (serialized_properties == nullptr ? "" : serialized_properties);
  g_free(serialized_properties);
  if (properties != nullptr) gst_structure_free(properties);
  return identifier;
}

GstDeviceMonitor* start_audio_device_monitor(const char* device_class,
                                             std::string* error) {
  GstDeviceMonitor* monitor = gst_device_monitor_new();
  if (monitor == nullptr) {
    *error = "Could not create the GStreamer audio device monitor.";
    return nullptr;
  }
  gst_device_monitor_add_filter(monitor, device_class, nullptr);
  if (!gst_device_monitor_start(monitor)) {
    *error = std::string("Could not enumerate GStreamer ") + device_class +
             " devices.";
    gst_object_unref(monitor);
    return nullptr;
  }
  return monitor;
}

FlValue* list_gstreamer_audio_devices(const char* device_class,
                                      std::string* error) {
  if (!gst_is_initialized()) gst_init(nullptr, nullptr);
  GstDeviceMonitor* monitor = start_audio_device_monitor(device_class, error);
  if (monitor == nullptr) return nullptr;

  FlValue* result = fl_value_new_list();
  GList* devices = gst_device_monitor_get_devices(monitor);
  for (GList* item = devices; item != nullptr; item = item->next) {
    auto* device = GST_DEVICE(item->data);
    FlValue* entry = fl_value_new_map();
    fl_value_set_string_take(
        entry, "id",
        fl_value_new_string(
            audio_device_identifier(device).c_str()));
    const gchar* display_name = gst_device_get_display_name(device);
    fl_value_set_string_take(
        entry, "name",
        fl_value_new_string(display_name == nullptr ? "" : display_name));
    fl_value_append_take(result, entry);
    gst_object_unref(device);
  }
  g_list_free(devices);
  gst_device_monitor_stop(monitor);
  gst_object_unref(monitor);
  return result;
}

FlValue* list_audio_capture_devices(std::string* error) {
  return list_gstreamer_audio_devices("Audio/Source", error);
}

FlValue* list_audio_output_devices(std::string* error) {
  return list_gstreamer_audio_devices("Audio/Sink", error);
}

struct BluRayPlaylistRequest {
  FlMethodCall* call;
  std::string device_path;
  uint32_t minimum_title_length_seconds;
};

struct BluRayPlaylistMetadata {
  uint32_t playlist_id;
  uint64_t duration_seconds;
  uint32_t chapter_count;
  uint32_t clip_count;
  bool is_main_title;
};

struct BluRayPlaylistListRequest {
  FlMethodCall* call;
  std::string device_path;
  uint32_t minimum_title_length_seconds;
  std::vector<BluRayPlaylistMetadata> playlists;
};

bool find_bluray_main_playlist(const std::string& device_path,
                               uint32_t minimum_title_length_seconds,
                               uint32_t* playlist_id,
                               std::string* error) {
  BLURAY* bluray = bd_open(device_path.c_str(), nullptr);
  if (bluray == nullptr) {
    *error = "Could not open the Blu-ray device or folder.";
    return false;
  }

  uint32_t title_count = bd_get_titles(
      bluray, TITLES_RELEVANT, minimum_title_length_seconds);
  if (title_count == 0 && minimum_title_length_seconds > 0) {
    title_count = bd_get_titles(bluray, TITLES_RELEVANT, 0);
  }
  if (title_count == 0) {
    bd_close(bluray);
    *error = "No playable Blu-ray playlists were found.";
    return false;
  }

  const int main_title_index = bd_get_main_title(bluray);
  if (main_title_index >= 0 &&
      static_cast<uint32_t>(main_title_index) < title_count) {
    BLURAY_TITLE_INFO* main_title =
        bd_get_title_info(bluray, static_cast<uint32_t>(main_title_index), 0);
    if (main_title != nullptr && main_title->playlist <= 99999) {
      *playlist_id = main_title->playlist;
      bd_free_title_info(main_title);
      bd_close(bluray);
      return true;
    }
    if (main_title != nullptr) {
      bd_free_title_info(main_title);
    }
  }

  bool found_title = false;
  uint64_t longest_duration = 0;
  uint32_t selected_playlist = 0;
  for (uint32_t title_index = 0; title_index < title_count; ++title_index) {
    BLURAY_TITLE_INFO* title = bd_get_title_info(bluray, title_index, 0);
    if (title == nullptr) continue;
    if (!found_title || title->duration > longest_duration) {
      found_title = true;
      longest_duration = title->duration;
      selected_playlist = title->playlist;
    }
    bd_free_title_info(title);
  }
  bd_close(bluray);

  if (!found_title || selected_playlist > 99999) {
    *error = "Could not identify a valid Blu-ray playlist.";
    return false;
  }
  *playlist_id = selected_playlist;
  return true;
}

bool list_bluray_playlists(
    const std::string& device_path,
    uint32_t minimum_title_length_seconds,
    std::vector<BluRayPlaylistMetadata>* playlists,
    std::string* error) {
  BLURAY* bluray = bd_open(device_path.c_str(), nullptr);
  if (bluray == nullptr) {
    *error = "Could not open the Blu-ray device or folder.";
    return false;
  }

  uint32_t title_count = bd_get_titles(
      bluray, TITLES_RELEVANT, minimum_title_length_seconds);
  if (title_count == 0 && minimum_title_length_seconds > 0) {
    title_count = bd_get_titles(bluray, TITLES_RELEVANT, 0);
  }
  if (title_count == 0) {
    bd_close(bluray);
    *error = "No playable Blu-ray playlists were found.";
    return false;
  }

  const int main_title_index = bd_get_main_title(bluray);
  playlists->reserve(title_count);
  for (uint32_t title_index = 0; title_index < title_count; ++title_index) {
    BLURAY_TITLE_INFO* title = bd_get_title_info(bluray, title_index, 0);
    if (title == nullptr) continue;
    if (title->playlist <= 99999) {
      playlists->push_back(BluRayPlaylistMetadata{
          title->playlist,
          title->duration / 90000,
          title->chapter_count,
          title->clip_count,
          main_title_index >= 0 &&
              title_index == static_cast<uint32_t>(main_title_index)});
    }
    bd_free_title_info(title);
  }
  bd_close(bluray);

  if (playlists->empty()) {
    *error = "Could not identify valid Blu-ray playlists.";
    return false;
  }
  return true;
}

void destroy_bluray_playlist_request(gpointer data) {
  auto* request = static_cast<BluRayPlaylistRequest*>(data);
  g_object_unref(request->call);
  delete request;
}

void destroy_bluray_playlist_list_request(gpointer data) {
  auto* request = static_cast<BluRayPlaylistListRequest*>(data);
  g_object_unref(request->call);
  delete request;
}

void on_bluray_playlist_query_completed(GObject* source_object,
                                       GAsyncResult* result,
                                       gpointer user_data) {
  static_cast<void>(source_object);
  static_cast<void>(user_data);
  GTask* task = G_TASK(result);
  auto* request =
      static_cast<BluRayPlaylistRequest*>(g_task_get_task_data(task));
  GError* error = nullptr;
  const gssize playlist_id = g_task_propagate_int(task, &error);
  if (error != nullptr) {
    respond_error(request->call, "bluray_playlist_failed", error->message);
    g_error_free(error);
    return;
  }
  respond(request->call, fl_value_new_int(playlist_id));
}

void on_bluray_playlist_list_completed(GObject* source_object,
                                       GAsyncResult* result,
                                       gpointer user_data) {
  static_cast<void>(source_object);
  static_cast<void>(user_data);
  GTask* task = G_TASK(result);
  auto* request =
      static_cast<BluRayPlaylistListRequest*>(g_task_get_task_data(task));
  GError* error = nullptr;
  const gboolean succeeded = g_task_propagate_boolean(task, &error);
  if (!succeeded) {
    respond_error(request->call, "bluray_playlist_list_failed",
                  error == nullptr ? "Could not list Blu-ray playlists."
                                   : error->message);
    if (error != nullptr) g_error_free(error);
    return;
  }

  FlValue* result_list = fl_value_new_list();
  for (const auto& playlist : request->playlists) {
    FlValue* entry = fl_value_new_map();
    fl_value_set_string_take(
        entry, "playlistId",
        fl_value_new_int(static_cast<int64_t>(playlist.playlist_id)));
    fl_value_set_string_take(
        entry, "durationSeconds",
        fl_value_new_int(static_cast<int64_t>(playlist.duration_seconds)));
    fl_value_set_string_take(
        entry, "chapterCount",
        fl_value_new_int(static_cast<int64_t>(playlist.chapter_count)));
    fl_value_set_string_take(
        entry, "clipCount",
        fl_value_new_int(static_cast<int64_t>(playlist.clip_count)));
    fl_value_set_string_take(
        entry, "isMainTitle", fl_value_new_bool(playlist.is_main_title));
    fl_value_append_take(result_list, entry);
  }
  respond(request->call, result_list);
}

void find_bluray_playlist_in_background(GTask* task,
                                        gpointer source_object,
                                        gpointer task_data,
                                        GCancellable* cancellable) {
  static_cast<void>(source_object);
  static_cast<void>(cancellable);
  auto* request = static_cast<BluRayPlaylistRequest*>(task_data);
  uint32_t playlist_id = 0;
  std::string error;
  if (!find_bluray_main_playlist(
          request->device_path, request->minimum_title_length_seconds,
          &playlist_id, &error)) {
    g_task_return_new_error(task, G_IO_ERROR, G_IO_ERROR_FAILED, "%s",
                            error.c_str());
    return;
  }
  g_task_return_int(task, static_cast<gssize>(playlist_id));
}

void list_bluray_playlists_in_background(GTask* task,
                                         gpointer source_object,
                                         gpointer task_data,
                                         GCancellable* cancellable) {
  static_cast<void>(source_object);
  static_cast<void>(cancellable);
  auto* request = static_cast<BluRayPlaylistListRequest*>(task_data);
  std::string error;
  if (!list_bluray_playlists(request->device_path,
                             request->minimum_title_length_seconds,
                             &request->playlists, &error)) {
    g_task_return_new_error(task, G_IO_ERROR, G_IO_ERROR_FAILED, "%s",
                            error.c_str());
    return;
  }
  g_task_return_boolean(task, TRUE);
}

GstDevice* find_gstreamer_audio_device(const std::string& identifier,
                                       const char* device_class,
                                       std::string* error) {
  GstDeviceMonitor* monitor = start_audio_device_monitor(device_class, error);
  if (monitor == nullptr) return nullptr;
  GstDevice* selected = nullptr;
  GList* devices = gst_device_monitor_get_devices(monitor);
  for (GList* item = devices; item != nullptr; item = item->next) {
    auto* device = GST_DEVICE(item->data);
    if (audio_device_identifier(device) == identifier) {
      selected = GST_DEVICE(gst_object_ref(device));
    }
    gst_object_unref(device);
  }
  g_list_free(devices);
  gst_device_monitor_stop(monitor);
  gst_object_unref(monitor);
  if (selected == nullptr) {
    *error = std::string("The selected GStreamer ") + device_class +
             " device is no longer available.";
  }
  return selected;
}

bool create_live_v4l2_audio_capture_pipeline(Plugin* plugin,
                                            const std::string& audio_device_id,
                                            std::string* error) {
  if (!gst_is_initialized()) gst_init(nullptr, nullptr);
  GstDevice* audio_device =
      find_gstreamer_audio_device(audio_device_id, "Audio/Source", error);
  if (audio_device == nullptr) return false;

  GstElement* pipeline = gst_pipeline_new("rein-player-v4l2-audio-capture");
  GstElement* video_source = gst_element_factory_make("v4l2src", nullptr);
  GstElement* video_convert = gst_element_factory_make("videoconvert", nullptr);
  GstElement* caps_filter = gst_element_factory_make("capsfilter", nullptr);
  GstElement* video_sink = gst_element_factory_make("appsink", nullptr);
  GstElement* audio_source =
      gst_device_create_element(audio_device, "audio-capture-source");
  gst_object_unref(audio_device);
  GstElement* audio_queue = gst_element_factory_make("queue", nullptr);
  GstElement* audio_convert = gst_element_factory_make("audioconvert", nullptr);
  GstElement* audio_resample = gst_element_factory_make("audioresample", nullptr);
  GstElement* audio_volume = gst_element_factory_make("volume", nullptr);
  GstElement* audio_equalizer =
      plugin->audio_equalizer_enabled
          ? gst_element_factory_make("equalizer-nbands", nullptr)
          : nullptr;
  GstElement* audio_sink = gst_element_factory_make("autoaudiosink", nullptr);
  if (pipeline == nullptr || video_source == nullptr ||
      video_convert == nullptr || caps_filter == nullptr ||
      video_sink == nullptr || audio_source == nullptr ||
      audio_queue == nullptr || audio_convert == nullptr ||
      audio_resample == nullptr || audio_volume == nullptr ||
      (plugin->audio_equalizer_enabled && audio_equalizer == nullptr) ||
      audio_sink == nullptr) {
    if (pipeline != nullptr) gst_object_unref(pipeline);
    if (video_source != nullptr) gst_object_unref(video_source);
    if (video_convert != nullptr) gst_object_unref(video_convert);
    if (caps_filter != nullptr) gst_object_unref(caps_filter);
    if (video_sink != nullptr) gst_object_unref(video_sink);
    if (audio_source != nullptr) gst_object_unref(audio_source);
    if (audio_queue != nullptr) gst_object_unref(audio_queue);
    if (audio_convert != nullptr) gst_object_unref(audio_convert);
    if (audio_resample != nullptr) gst_object_unref(audio_resample);
    if (audio_volume != nullptr) gst_object_unref(audio_volume);
    if (audio_equalizer != nullptr) gst_object_unref(audio_equalizer);
    if (audio_sink != nullptr) gst_object_unref(audio_sink);
    *error = "Synchronized V4L2 audio capture requires GStreamer video, "
             "audio, and output sink plugins (apt packages "
             "gstreamer1.0-plugins-good, gstreamer1.0-alsa, and "
             "gstreamer1.0-pipewire).";
    return false;
  }
  if (audio_equalizer != nullptr &&
      !set_gstreamer_audio_equalizer_bands(
          audio_equalizer, plugin->audio_equalizer_gains, error)) {
    gst_object_unref(pipeline);
    gst_object_unref(video_source);
    gst_object_unref(video_convert);
    gst_object_unref(caps_filter);
    gst_object_unref(video_sink);
    gst_object_unref(audio_source);
    gst_object_unref(audio_queue);
    gst_object_unref(audio_convert);
    gst_object_unref(audio_resample);
    gst_object_unref(audio_volume);
    gst_object_unref(audio_equalizer);
    gst_object_unref(audio_sink);
    return false;
  }

  GParamSpec* device_property =
      g_object_class_find_property(G_OBJECT_GET_CLASS(video_source), "device");
  if (device_property == nullptr ||
      (device_property->flags & G_PARAM_WRITABLE) == 0 ||
      G_PARAM_SPEC_VALUE_TYPE(device_property) != G_TYPE_STRING) {
    gst_object_unref(pipeline);
    gst_object_unref(video_source);
    gst_object_unref(video_convert);
    gst_object_unref(caps_filter);
    gst_object_unref(video_sink);
    gst_object_unref(audio_source);
    gst_object_unref(audio_queue);
    gst_object_unref(audio_convert);
    gst_object_unref(audio_resample);
    gst_object_unref(audio_volume);
    if (audio_equalizer != nullptr) gst_object_unref(audio_equalizer);
    gst_object_unref(audio_sink);
    *error = "The V4L2 source does not accept a capture device path.";
    return false;
  }

  g_object_set(video_source, "device", plugin->source_device.c_str(), nullptr);
  GstCaps* caps = gst_caps_new_simple(
      "video/x-raw", "format", G_TYPE_STRING, "RGBA", nullptr);
  g_object_set(caps_filter, "caps", caps, nullptr);
  gst_app_sink_set_caps(GST_APP_SINK(video_sink), caps);
  gst_caps_unref(caps);
  gst_app_sink_set_max_buffers(GST_APP_SINK(video_sink), 2);
  gst_app_sink_set_drop(GST_APP_SINK(video_sink), TRUE);
  g_object_set(video_sink, "sync", TRUE, nullptr);

  gst_bin_add_many(
      GST_BIN(pipeline), video_source, video_convert, caps_filter, video_sink,
      audio_source, audio_queue, audio_convert, audio_resample, audio_volume,
      audio_sink, nullptr);
  if (audio_equalizer != nullptr) {
    gst_bin_add(GST_BIN(pipeline), audio_equalizer);
  }
  if (!gst_element_link_many(video_source, video_convert, caps_filter,
                             video_sink, nullptr) ||
      (audio_equalizer == nullptr
           ? !gst_element_link_many(audio_source, audio_queue, audio_convert,
                                    audio_resample, audio_volume, audio_sink,
                                    nullptr)
           : !gst_element_link_many(audio_source, audio_queue, audio_convert,
                                    audio_resample, audio_equalizer,
                                    audio_volume, audio_sink, nullptr))) {
    gst_object_unref(pipeline);
    *error = "Could not link the synchronized V4L2 audio capture pipeline.";
    return false;
  }

  GstAppSinkCallbacks callbacks = {};
  callbacks.new_sample = on_gstreamer_new_sample;
  gst_app_sink_set_callbacks(GST_APP_SINK(video_sink), &callbacks, plugin,
                             nullptr);
  GstBus* bus = gst_element_get_bus(pipeline);
  plugin->bus_watch_id =
      gst_bus_add_watch(bus, on_gstreamer_bus_message, plugin);
  gst_object_unref(bus);
  plugin->pipeline = pipeline;
  plugin->video_sink = video_sink;
  plugin->audio_volume = audio_volume;
  plugin->audio_equalizer = audio_equalizer;
  plugin->aspect_crop = nullptr;
  plugin->video_balance = nullptr;
  plugin->gaussian_blur = nullptr;
  plugin->gamma = nullptr;
  plugin->video_crop = nullptr;
  plugin->video_flip = nullptr;
  plugin->deinterlace = nullptr;
  plugin->video_filter = nullptr;
  plugin->about_to_finish_handler = 0;
  plugin->chapter_starts.clear();
  plugin->completed = false;
  plugin->error.clear();

  if (gst_element_set_state(pipeline, GST_STATE_PAUSED) ==
      GST_STATE_CHANGE_FAILURE) {
    *error = "The V4L2 audio/video capture sources could not be opened.";
    destroy_gstreamer_pipeline(plugin);
    return false;
  }
  plugin->live_v4l2_audio_capture = true;
  return true;
}

gboolean on_v4l2_timeshift_bus_message(GstBus* bus,
                                      GstMessage* message,
                                      gpointer user_data) {
  static_cast<void>(bus);
  if (GST_MESSAGE_TYPE(message) == GST_MESSAGE_ERROR) {
    auto* plugin = static_cast<Plugin*>(user_data);
    GError* error = nullptr;
    gchar* debug = nullptr;
    gst_message_parse_error(message, &error, &debug);
    plugin->v4l2_timeshift_error =
        error == nullptr ? "GStreamer V4L2 timeshift failed."
                         : error->message;
    g_clear_error(&error);
    g_free(debug);
  }
  return G_SOURCE_CONTINUE;
}

void remove_v4l2_timeshift_files(const std::string& directory) {
  if (directory.empty()) return;
  GError* error = nullptr;
  GDir* entries = g_dir_open(directory.c_str(), 0, &error);
  if (entries != nullptr) {
    const gchar* name = nullptr;
    while ((name = g_dir_read_name(entries)) != nullptr) {
      gchar* path = g_build_filename(directory.c_str(), name, nullptr);
      if (g_remove(path) != 0 && errno != ENOENT) {
        g_warning("Could not remove a V4L2 timeshift file: %s",
                  g_strerror(errno));
      }
      g_free(path);
    }
    g_dir_close(entries);
  }
  g_clear_error(&error);
  if (g_rmdir(directory.c_str()) != 0 && errno != ENOENT) {
    g_warning("Could not remove the V4L2 timeshift directory: %s",
              g_strerror(errno));
  }
}

void stop_v4l2_timeshift(Plugin* plugin) {
  if (plugin->v4l2_timeshift_pipeline != nullptr) {
    gst_element_set_state(plugin->v4l2_timeshift_pipeline, GST_STATE_NULL);
    if (plugin->v4l2_timeshift_bus_watch_id != 0) {
      g_source_remove(plugin->v4l2_timeshift_bus_watch_id);
      plugin->v4l2_timeshift_bus_watch_id = 0;
    }
    gst_object_unref(plugin->v4l2_timeshift_pipeline);
    plugin->v4l2_timeshift_pipeline = nullptr;
  }
  remove_v4l2_timeshift_files(plugin->v4l2_timeshift_directory);
  plugin->v4l2_timeshift_directory.clear();
  plugin->v4l2_timeshift_error.clear();
}

void on_v4l2_timeshift_decode_pad(GstElement* decodebin,
                                 GstPad* source_pad,
                                 gpointer user_data) {
  static_cast<void>(decodebin);
  auto* converter = GST_ELEMENT(user_data);
  GstCaps* caps = gst_pad_get_current_caps(source_pad);
  if (caps == nullptr) caps = gst_pad_query_caps(source_pad, nullptr);
  if (caps == nullptr || gst_caps_is_empty(caps)) {
    if (caps != nullptr) gst_caps_unref(caps);
    return;
  }
  const GstStructure* structure = gst_caps_get_structure(caps, 0);
  const gchar* media_type = gst_structure_get_name(structure);
  if (g_str_has_prefix(media_type, "video/")) {
    GstPad* sink_pad = gst_element_get_static_pad(converter, "sink");
    if (sink_pad != nullptr && !gst_pad_is_linked(sink_pad)) {
      gst_pad_link(source_pad, sink_pad);
    }
    if (sink_pad != nullptr) gst_object_unref(sink_pad);
  }
  gst_caps_unref(caps);
}

bool create_v4l2_timeshift_pipeline(Plugin* plugin,
                                   const std::string& device_path,
                                   const std::string& audio_device_id,
                                   std::string* playback_uri,
                                   std::string* error) {
  if (!gst_is_initialized()) gst_init(nullptr, nullptr);
  GError* directory_error = nullptr;
  gchar* directory = g_dir_make_tmp("rein-player-v4l2-timeshift-XXXXXX",
                                    &directory_error);
  if (directory == nullptr) {
    *error = directory_error == nullptr
                 ? "Could not create a temporary V4L2 timeshift directory."
                 : directory_error->message;
    g_clear_error(&directory_error);
    return false;
  }
  g_clear_error(&directory_error);
  plugin->v4l2_timeshift_directory = directory;
  g_free(directory);

  GstDevice* audio_device = nullptr;
  if (!audio_device_id.empty()) {
    audio_device = find_gstreamer_audio_device(
        audio_device_id, "Audio/Source", error);
    if (audio_device == nullptr) {
      stop_v4l2_timeshift(plugin);
      return false;
    }
  }

  GstElement* pipeline = gst_pipeline_new("rein-player-v4l2-timeshift");
  GstElement* source = gst_element_factory_make("v4l2src", nullptr);
  GstElement* decoder = gst_element_factory_make("decodebin", nullptr);
  GstElement* convert = gst_element_factory_make("videoconvert", nullptr);
  GstElement* caps_filter = gst_element_factory_make("capsfilter", nullptr);
  GstElement* encoder = gst_element_factory_make("x264enc", nullptr);
  GstElement* parser = gst_element_factory_make("h264parse", nullptr);
  GstElement* video_queue = gst_element_factory_make("queue", nullptr);
  GstElement* hls_sink = gst_element_factory_make("hlssink2", nullptr);
  GstElement* audio_source =
      audio_device == nullptr
          ? nullptr
          : gst_device_create_element(audio_device, "audio-capture-source");
  if (audio_device != nullptr) gst_object_unref(audio_device);
  if (!audio_device_id.empty() && audio_source == nullptr) {
    stop_v4l2_timeshift(plugin);
    *error = "The selected audio capture device could not be opened.";
    return false;
  }
  GstElement* audio_queue =
      audio_source == nullptr ? nullptr
                              : gst_element_factory_make("queue", nullptr);
  GstElement* audio_convert =
      audio_source == nullptr
          ? nullptr
          : gst_element_factory_make("audioconvert", nullptr);
  GstElement* audio_resample =
      audio_source == nullptr
          ? nullptr
          : gst_element_factory_make("audioresample", nullptr);
  GstElement* audio_encoder =
      audio_source == nullptr
          ? nullptr
          : gst_element_factory_make("avenc_aac", nullptr);
  GstElement* audio_parser =
      audio_source == nullptr
          ? nullptr
          : gst_element_factory_make("aacparse", nullptr);
  const bool elements_created =
      pipeline != nullptr && source != nullptr && decoder != nullptr &&
      convert != nullptr && caps_filter != nullptr && encoder != nullptr &&
      parser != nullptr && video_queue != nullptr && hls_sink != nullptr &&
      (audio_source == nullptr ||
       (audio_queue != nullptr && audio_convert != nullptr &&
        audio_resample != nullptr && audio_encoder != nullptr &&
        audio_parser != nullptr));
  if (!elements_created) {
    if (pipeline != nullptr) gst_object_unref(pipeline);
    if (source != nullptr) gst_object_unref(source);
    if (decoder != nullptr) gst_object_unref(decoder);
    if (convert != nullptr) gst_object_unref(convert);
    if (caps_filter != nullptr) gst_object_unref(caps_filter);
    if (encoder != nullptr) gst_object_unref(encoder);
    if (parser != nullptr) gst_object_unref(parser);
    if (video_queue != nullptr) gst_object_unref(video_queue);
    if (hls_sink != nullptr) gst_object_unref(hls_sink);
    if (audio_source != nullptr) gst_object_unref(audio_source);
    if (audio_queue != nullptr) gst_object_unref(audio_queue);
    if (audio_convert != nullptr) gst_object_unref(audio_convert);
    if (audio_resample != nullptr) gst_object_unref(audio_resample);
    if (audio_encoder != nullptr) gst_object_unref(audio_encoder);
    if (audio_parser != nullptr) gst_object_unref(audio_parser);
    stop_v4l2_timeshift(plugin);
    *error =
        "V4L2 timeshift requires GStreamer x264/HLS plugins (apt packages "
        "gstreamer1.0-plugins-ugly and gstreamer1.0-plugins-bad). Audio "
        "timeshift also requires gstreamer1.0-libav.";
    return false;
  }

  const std::string playlist_path =
      plugin->v4l2_timeshift_directory + "/playlist.m3u8";
  const std::string segment_pattern =
      plugin->v4l2_timeshift_directory + "/segment-%08d.ts";
  g_object_set(source, "device", device_path.c_str(), nullptr);
  GstCaps* video_caps =
      gst_caps_new_simple("video/x-raw", "format", G_TYPE_STRING, "I420",
                          nullptr);
  g_object_set(caps_filter, "caps", video_caps, nullptr);
  gst_caps_unref(video_caps);
  gst_util_set_object_arg(G_OBJECT(encoder), "speed-preset", "ultrafast");
  gst_util_set_object_arg(G_OBJECT(encoder), "tune", "zerolatency");
  gst_util_set_object_arg(G_OBJECT(encoder), "pass", "cbr");
  g_object_set(encoder, "bitrate", 3500, "key-int-max", 120,
               "vbv-buf-capacity", 2000, nullptr);
  g_object_set(hls_sink, "location", segment_pattern.c_str(),
               "playlist-location", playlist_path.c_str(), "target-duration",
               4, "playlist-length", 900, "max-files", 902, nullptr);
  gst_bin_add_many(GST_BIN(pipeline), source, decoder, convert, caps_filter,
                   encoder, parser, video_queue, hls_sink, nullptr);
  g_signal_connect(decoder, "pad-added",
                   G_CALLBACK(on_v4l2_timeshift_decode_pad), convert);
  bool linked = gst_element_link(source, decoder) &&
                gst_element_link_many(convert, caps_filter, encoder, parser,
                                      video_queue, hls_sink, nullptr);
  if (audio_source != nullptr) {
    g_object_set(audio_encoder, "bitrate", 128000, nullptr);
    gst_bin_add_many(GST_BIN(pipeline), audio_source, audio_queue,
                     audio_convert, audio_resample, audio_encoder,
                     audio_parser, nullptr);
    linked = linked &&
             gst_element_link_many(audio_source, audio_queue, audio_convert,
                                   audio_resample, audio_encoder, audio_parser,
                                   hls_sink, nullptr);
  }
  if (!linked) {
    gst_object_unref(pipeline);
    stop_v4l2_timeshift(plugin);
    *error = "Could not link the V4L2 timeshift capture pipeline.";
    return false;
  }

  GstBus* bus = gst_element_get_bus(pipeline);
  plugin->v4l2_timeshift_bus_watch_id =
      gst_bus_add_watch(bus, on_v4l2_timeshift_bus_message, plugin);
  gst_object_unref(bus);
  if (plugin->v4l2_timeshift_bus_watch_id == 0) {
    gst_element_set_state(pipeline, GST_STATE_NULL);
    gst_object_unref(pipeline);
    stop_v4l2_timeshift(plugin);
    *error = "Could not monitor the V4L2 timeshift recorder.";
    return false;
  }
  if (gst_element_set_state(pipeline, GST_STATE_PLAYING) ==
      GST_STATE_CHANGE_FAILURE) {
    gst_element_set_state(pipeline, GST_STATE_NULL);
    g_source_remove(plugin->v4l2_timeshift_bus_watch_id);
    plugin->v4l2_timeshift_bus_watch_id = 0;
    gst_object_unref(pipeline);
    stop_v4l2_timeshift(plugin);
    *error = "The V4L2 timeshift capture pipeline could not be started.";
    return false;
  }
  plugin->v4l2_timeshift_pipeline = pipeline;
  GError* uri_error = nullptr;
  gchar* uri = g_filename_to_uri(playlist_path.c_str(), nullptr, &uri_error);
  if (uri == nullptr) {
    stop_v4l2_timeshift(plugin);
    *error = uri_error == nullptr ? "Could not open the timeshift playlist."
                                  : uri_error->message;
    g_clear_error(&uri_error);
    return false;
  }
  *playback_uri = uri;
  g_free(uri);
  return true;
}

unsigned vlc_video_setup(void** opaque,
                        char* chroma,
                        unsigned* width,
                        unsigned* height,
                        unsigned* pitches,
                        unsigned* lines) {
  auto* plugin = static_cast<Plugin*>(*opaque);
  std::memcpy(chroma, "RV32", 4);
  const unsigned source_width = std::max(1U, *width);
  const unsigned source_height = std::max(1U, *height);
  if (source_width > G_MAXINT || source_height > G_MAXINT) return 0;
  unsigned safe_width = source_width;
  unsigned safe_height = source_height;
  std::string resize_condition;
  int target_width = 0;
  int target_height = 0;
  {
    std::lock_guard<std::mutex> lock(plugin->video_resize_mutex);
    resize_condition = plugin->video_resize_condition;
    target_width = plugin->video_resize_width;
    target_height = plugin->video_resize_height;
  }
  if (video_resize_condition_applies(
          resize_condition, static_cast<int>(source_width),
          static_cast<int>(source_height), target_width, target_height)) {
    const double source_aspect =
        static_cast<double>(source_width) / source_height;
    const double display_aspect =
        vlc_video_display_aspect_ratio(plugin, source_aspect);
    const auto dimensions =
        fit_video_dimensions(target_width, target_height, display_aspect);
    safe_width = static_cast<unsigned>(dimensions.first);
    safe_height = static_cast<unsigned>(dimensions.second);
  }
  if (safe_width > G_MAXUINT / 4 ||
      safe_height > G_MAXSIZE / (static_cast<size_t>(safe_width) * 4)) {
    return 0;
  }
  *width = safe_width;
  *height = safe_height;
  pitches[0] = safe_width * 4;
  lines[0] = safe_height;
  {
    std::lock_guard<std::mutex> lock(plugin->vlc_frame_mutex);
    plugin->vlc_width = safe_width;
    plugin->vlc_height = safe_height;
    plugin->vlc_frame.resize(static_cast<size_t>(safe_width) *
                             safe_height * 4);
  }
  return 1;
}

void* vlc_video_lock(void* opaque, void** planes) {
  auto* plugin = static_cast<Plugin*>(opaque);
  plugin->vlc_frame_mutex.lock();
  *planes = plugin->vlc_frame.data();
  return plugin->vlc_frame.data();
}

void vlc_video_unlock(void* opaque, void* picture, void* const* planes) {
  static_cast<void>(picture);
  static_cast<void>(planes);
  auto* plugin = static_cast<Plugin*>(opaque);
  plugin->vlc_frame_mutex.unlock();
}

void vlc_video_display(void* opaque, void* picture) {
  static_cast<void>(picture);
  auto* plugin = static_cast<Plugin*>(opaque);
  std::vector<uint8_t> rgba;
  uint32_t width;
  uint32_t height;
  {
    std::lock_guard<std::mutex> lock(plugin->vlc_frame_mutex);
    width = plugin->vlc_width;
    height = plugin->vlc_height;
    rgba.resize(plugin->vlc_frame.size());
    for (size_t index = 0; index + 3 < plugin->vlc_frame.size(); index += 4) {
      rgba[index] = plugin->vlc_frame[index + 2];
      rgba[index + 1] = plugin->vlc_frame[index + 1];
      rgba[index + 2] = plugin->vlc_frame[index];
      rgba[index + 3] = 255;
    }
  }
  publish_frame(plugin, std::move(rgba), width, height);
}

void on_vlc_media_player_event(const libvlc_event_t* event, void* opaque) {
  auto* plugin = static_cast<Plugin*>(opaque);
  if (event->type == libvlc_MediaPlayerMediaChanged) {
    std::lock_guard<std::mutex> lock(plugin->vlc_transition_mutex);
    auto* new_media = event->u.media_player_media_changed.new_media;
    bool is_pending_media =
        plugin->vlc_pending_media != nullptr &&
        new_media == plugin->vlc_pending_media;
    if (!is_pending_media && new_media != nullptr &&
        !plugin->vlc_pending_mrl.empty()) {
      char* mrl = libvlc_media_get_mrl(new_media);
      is_pending_media = mrl != nullptr && plugin->vlc_pending_mrl == mrl;
      if (mrl != nullptr) libvlc_free(mrl);
    }
    if (is_pending_media) {
      plugin->vlc_pending_media_index = -1;
      libvlc_media_release(plugin->vlc_pending_media);
      plugin->vlc_pending_media = nullptr;
      plugin->vlc_pending_mrl.clear();
      plugin->vlc_transition_pending = false;
      plugin->vlc_transition_failed = false;
      ++plugin->transition_count;
    }
  } else if (event->type == libvlc_MediaPlayerEncounteredError) {
    std::lock_guard<std::mutex> lock(plugin->vlc_transition_mutex);
    if (plugin->vlc_pending_media != nullptr) {
      plugin->vlc_pending_media_index = -1;
      libvlc_media_release(plugin->vlc_pending_media);
      plugin->vlc_pending_media = nullptr;
      plugin->vlc_pending_mrl.clear();
      plugin->vlc_transition_pending = false;
      plugin->vlc_transition_failed = true;
    }
  }
}

gboolean apply_vlc_pending_seek(gpointer opaque) {
  auto* plugin = static_cast<Plugin*>(opaque);
  if (plugin->vlc_player == nullptr || plugin->vlc_pending_seek_ms < 0) {
    plugin->vlc_pending_seek_timeout_id = 0;
    return G_SOURCE_REMOVE;
  }
  const auto state = libvlc_media_player_get_state(plugin->vlc_player);
  if (state == libvlc_Playing || state == libvlc_Paused) {
    libvlc_media_player_set_time(plugin->vlc_player,
                                 plugin->vlc_pending_seek_ms);
    plugin->vlc_pending_seek_ms = -1;
    plugin->vlc_pending_seek_timeout_id = 0;
    return G_SOURCE_REMOVE;
  }
  return G_SOURCE_CONTINUE;
}

void schedule_vlc_pending_seek(Plugin* plugin) {
  if (plugin->vlc_pending_seek_ms >= 0 &&
      plugin->vlc_pending_seek_timeout_id == 0) {
    plugin->vlc_pending_seek_timeout_id =
        g_timeout_add(50, apply_vlc_pending_seek, plugin);
  }
}

libvlc_media_t* create_vlc_media(Plugin* plugin,
                                 const gchar* location,
                                 std::string* error) {
  gchar* uri = nullptr;
  if (!parse_media_uri(location, &uri, error)) return nullptr;
  libvlc_media_t* media = nullptr;
  if (g_str_has_prefix(uri, "file://")) {
    gchar* file_path = g_filename_from_uri(uri, nullptr, nullptr);
    if (file_path != nullptr) {
      media = libvlc_media_new_path(plugin->vlc_instance, file_path);
      g_free(file_path);
    }
  } else {
    media = libvlc_media_new_location(plugin->vlc_instance, uri);
  }
  g_free(uri);
  if (media == nullptr) {
    *error = "libVLC could not open the requested media location.";
  }
  return media;
}

bool initialize_vlc(Plugin* plugin, std::string* error) {
  if (plugin->vlc_player != nullptr &&
      plugin->vlc_list_player != nullptr) {
    return true;
  }
  plugin->vlc_instance = libvlc_new(0, nullptr);
  if (plugin->vlc_instance == nullptr) {
    *error = "Could not initialize libVLC.";
    return false;
  }
  plugin->vlc_player = libvlc_media_player_new(plugin->vlc_instance);
  if (plugin->vlc_player == nullptr) {
    libvlc_release(plugin->vlc_instance);
    plugin->vlc_instance = nullptr;
    *error = "Could not create a libVLC media player.";
    return false;
  }
  plugin->vlc_list_player =
      libvlc_media_list_player_new(plugin->vlc_instance);
  if (plugin->vlc_list_player == nullptr) {
    libvlc_media_player_release(plugin->vlc_player);
    plugin->vlc_player = nullptr;
    libvlc_release(plugin->vlc_instance);
    plugin->vlc_instance = nullptr;
    *error = "Could not create a libVLC media-list player.";
    return false;
  }
  libvlc_media_list_player_set_media_player(plugin->vlc_list_player,
                                            plugin->vlc_player);
  plugin->vlc_event_manager =
      libvlc_media_player_event_manager(plugin->vlc_player);
  if (plugin->vlc_event_manager == nullptr ||
      libvlc_event_attach(plugin->vlc_event_manager,
                          libvlc_MediaPlayerMediaChanged,
                          on_vlc_media_player_event, plugin) != 0 ||
      libvlc_event_attach(plugin->vlc_event_manager,
                          libvlc_MediaPlayerEncounteredError,
                          on_vlc_media_player_event, plugin) != 0) {
    if (plugin->vlc_event_manager != nullptr) {
      libvlc_event_detach(plugin->vlc_event_manager,
                          libvlc_MediaPlayerMediaChanged,
                          on_vlc_media_player_event, plugin);
      libvlc_event_detach(plugin->vlc_event_manager,
                          libvlc_MediaPlayerEncounteredError,
                          on_vlc_media_player_event, plugin);
    }
    libvlc_media_list_player_release(plugin->vlc_list_player);
    plugin->vlc_list_player = nullptr;
    libvlc_media_player_release(plugin->vlc_player);
    plugin->vlc_player = nullptr;
    libvlc_release(plugin->vlc_instance);
    plugin->vlc_instance = nullptr;
    plugin->vlc_event_manager = nullptr;
    *error = "Could not attach libVLC media events.";
    return false;
  }
  libvlc_video_set_callbacks(plugin->vlc_player, vlc_video_lock,
                             vlc_video_unlock, vlc_video_display, plugin);
  libvlc_video_set_format_callbacks(plugin->vlc_player, vlc_video_setup,
                                    nullptr);
  apply_vlc_video_properties(plugin);
  return true;
}

bool open_vlc_media(Plugin* plugin,
                    const gchar* location,
                    std::string* error) {
  if (!initialize_vlc(plugin, error)) {
    return false;
  }
  libvlc_media_t* media = create_vlc_media(plugin, location, error);
  if (media == nullptr) {
    return false;
  }

  libvlc_media_list_player_stop(plugin->vlc_list_player);
  if (plugin->vlc_pending_seek_timeout_id != 0) {
    g_source_remove(plugin->vlc_pending_seek_timeout_id);
    plugin->vlc_pending_seek_timeout_id = 0;
  }
  plugin->vlc_pending_seek_ms = -1;
  {
    std::lock_guard<std::mutex> lock(plugin->vlc_transition_mutex);
    if (plugin->vlc_pending_media != nullptr) {
      libvlc_media_release(plugin->vlc_pending_media);
      plugin->vlc_pending_media = nullptr;
    }
    plugin->vlc_pending_mrl.clear();
    plugin->vlc_pending_media_index = -1;
    plugin->vlc_list_player_started = false;
    plugin->vlc_transition_pending = false;
    plugin->vlc_transition_failed = false;
  }
  libvlc_media_list_t* media_list = libvlc_media_list_new(plugin->vlc_instance);
  int add_result = -1;
  if (media_list != nullptr) {
    libvlc_media_list_lock(media_list);
    add_result = libvlc_media_list_add_media(media_list, media);
    libvlc_media_list_unlock(media_list);
  }
  if (media_list == nullptr || add_result != 0) {
    if (media_list != nullptr) libvlc_media_list_release(media_list);
    libvlc_media_release(media);
    *error = "Could not prepare the libVLC media queue.";
    return false;
  }

  plugin->completed = false;
  plugin->error.clear();
  libvlc_audio_output_device_set(
      plugin->vlc_player, nullptr,
      plugin->vlc_audio_output_device.empty()
          ? nullptr
          : plugin->vlc_audio_output_device.c_str());
  libvlc_media_player_set_media(plugin->vlc_player, media);
  libvlc_media_list_player_set_media_list(plugin->vlc_list_player, media_list);
  if (plugin->vlc_media_list != nullptr) {
    libvlc_media_list_release(plugin->vlc_media_list);
  }
  plugin->vlc_media_list = media_list;
  libvlc_media_release(media);
  if (!apply_vlc_audio_equalizer(plugin, error)) return false;
  return true;
}

FlValue* list_vlc_audio_output_devices(Plugin* plugin, std::string* error) {
  if (!initialize_vlc(plugin, error)) return nullptr;

  FlValue* result = fl_value_new_list();
  libvlc_audio_output_device_t* devices =
      libvlc_audio_output_device_enum(plugin->vlc_player);
  for (auto* device = devices; device != nullptr; device = device->p_next) {
    if (device->psz_device == nullptr || device->psz_device[0] == '\0') {
      continue;
    }
    FlValue* entry = fl_value_new_map();
    fl_value_set_string_take(
        entry, "id", fl_value_new_string(device->psz_device));
    fl_value_set_string_take(
        entry, "name",
        fl_value_new_string(device->psz_description == nullptr
                                ? device->psz_device
                                : device->psz_description));
    fl_value_append_take(result, entry);
  }
  if (devices != nullptr) {
    libvlc_audio_output_device_list_release(devices);
  }
  return result;
}

bool player_is_playing(Plugin* plugin) {
  if (plugin->backend == Backend::kGStreamer &&
      plugin->pipeline != nullptr) {
    GstState state = GST_STATE_NULL;
    gst_element_get_state(plugin->pipeline, &state, nullptr, 0);
    return state == GST_STATE_PLAYING;
  }
  if (plugin->backend == Backend::kVlc &&
      plugin->vlc_player != nullptr) {
    return libvlc_media_player_get_state(plugin->vlc_player) ==
           libvlc_Playing;
  }
  return false;
}

FlValue* get_player_state(Plugin* plugin) {
  FlValue* result = fl_value_new_map();
  double position = 0;
  double duration = 0;
  double subtitle_delay_seconds = 0;

  if (plugin->backend == Backend::kGStreamer &&
      plugin->pipeline != nullptr) {
    gint64 value = 0;
    if (gst_element_query_position(plugin->pipeline, GST_FORMAT_TIME, &value)) {
      position = static_cast<double>(value) / GST_SECOND;
    }
    if (gst_element_query_duration(plugin->pipeline, GST_FORMAT_TIME,
                                   &value)) {
      duration = static_cast<double>(value) / GST_SECOND;
    }
  } else if (plugin->backend == Backend::kVlc &&
             plugin->vlc_player != nullptr) {
    const auto current = libvlc_media_player_get_time(plugin->vlc_player);
    const auto total = libvlc_media_player_get_length(plugin->vlc_player);
    if (current > 0) {
      position = static_cast<double>(current) / 1000.0;
    }
    if (total > 0) {
      duration = static_cast<double>(total) / 1000.0;
    }
    const bool transition_failed = plugin->vlc_transition_failed.exchange(false);
    plugin->completed =
        transition_failed ||
        (libvlc_media_player_get_state(plugin->vlc_player) == libvlc_Ended &&
         !plugin->vlc_transition_pending.load());
    if (transition_failed) {
      plugin->error = "libVLC could not play the queued next media item.";
    }
  }

  fl_value_set_string_take(result, "backend",
                           fl_value_new_string(plugin->backend == Backend::kVlc
                                                   ? "vlc"
                                                   : plugin->backend ==
                                                             Backend::kGStreamer
                                                         ? "gstreamer"
                                                         : "mpv"));
  fl_value_set_string_take(result, "error",
                           fl_value_new_string(plugin->error.c_str()));
  fl_value_set_string_take(result, "isPlaying",
                           fl_value_new_bool(player_is_playing(plugin)));
  fl_value_set_string_take(result, "position",
                           fl_value_new_float(position));
  fl_value_set_string_take(result, "duration",
                           fl_value_new_float(duration));
  fl_value_set_string_take(result, "completed",
                           fl_value_new_bool(plugin->completed));
  fl_value_set_string_take(
      result, "transitionCount",
      fl_value_new_int(
          static_cast<int64_t>(plugin->transition_count.load())));
  FlValue* subtitle_tracks = fl_value_new_list();
  int current_subtitle_track = -1;
  if (plugin->backend == Backend::kGStreamer &&
      plugin->pipeline != nullptr && !plugin->live_screen_capture &&
      !plugin->live_v4l2_audio_capture) {
    gint subtitle_track_count = 0;
    gint64 subtitle_delay = 0;
    g_object_get(plugin->pipeline, "n-text", &subtitle_track_count,
                 "current-text", &current_subtitle_track,
                 "subtitle-offset", &subtitle_delay, nullptr);
    subtitle_delay_seconds =
        static_cast<double>(subtitle_delay) / static_cast<double>(GST_SECOND);
    for (gint index = 0; index < subtitle_track_count; ++index) {
      FlValue* track = fl_value_new_map();
      fl_value_set_string_take(track, "id", fl_value_new_int(index));
      fl_value_set_string_take(track, "title", fl_value_new_string(""));
      fl_value_append_take(subtitle_tracks, track);
    }
  } else if (plugin->backend == Backend::kVlc &&
             plugin->vlc_player != nullptr) {
    current_subtitle_track = libvlc_video_get_spu(plugin->vlc_player);
    subtitle_delay_seconds =
        static_cast<double>(
            libvlc_video_get_spu_delay(plugin->vlc_player)) /
        1000000.0;
    libvlc_track_description_t* descriptions =
        libvlc_video_get_spu_description(plugin->vlc_player);
    for (auto* description = descriptions; description != nullptr;
         description = description->p_next) {
      if (description->i_id < 0) continue;
      FlValue* track = fl_value_new_map();
      fl_value_set_string_take(
          track, "id", fl_value_new_int(description->i_id));
      fl_value_set_string_take(
          track, "title",
          fl_value_new_string(description->psz_name == nullptr
                                  ? ""
                                  : description->psz_name));
      fl_value_append_take(subtitle_tracks, track);
    }
    libvlc_track_description_list_release(descriptions);
  }
  fl_value_set_string_take(result, "subtitleTracks", subtitle_tracks);
  fl_value_set_string_take(
      result, "subtitleTrack", fl_value_new_int(current_subtitle_track));
  fl_value_set_string_take(result, "subtitleDelaySeconds",
                           fl_value_new_float(subtitle_delay_seconds));
  return result;
}

void clear_vlc_next_media(Plugin* plugin) {
  std::lock_guard<std::mutex> lock(plugin->vlc_transition_mutex);
  if (plugin->vlc_media_list != nullptr &&
      plugin->vlc_pending_media_index >= 0) {
    libvlc_media_list_lock(plugin->vlc_media_list);
    libvlc_media_list_remove_index(plugin->vlc_media_list,
                                   plugin->vlc_pending_media_index);
    libvlc_media_list_unlock(plugin->vlc_media_list);
  }
  plugin->vlc_pending_media_index = -1;
  plugin->vlc_transition_pending = false;
  plugin->vlc_transition_failed = false;
  if (plugin->vlc_pending_media != nullptr) {
    libvlc_media_release(plugin->vlc_pending_media);
    plugin->vlc_pending_media = nullptr;
  }
  plugin->vlc_pending_mrl.clear();
}

void stop_native_player(Plugin* plugin) {
  if (plugin->active_portal_capture_request != nullptr) {
    finish_portal_capture_request(
        plugin->active_portal_capture_request,
        "Live screen capture was interrupted.", true);
  }
  stop_v4l2_timeshift(plugin);
  destroy_gstreamer_pipeline(plugin);
  if (plugin->vlc_pending_seek_timeout_id != 0) {
    g_source_remove(plugin->vlc_pending_seek_timeout_id);
    plugin->vlc_pending_seek_timeout_id = 0;
  }
  plugin->vlc_pending_seek_ms = -1;
  if (plugin->vlc_list_player != nullptr) {
    libvlc_media_list_player_stop(plugin->vlc_list_player);
    plugin->vlc_list_player_started = false;
  } else if (plugin->vlc_player != nullptr) {
    libvlc_media_player_stop(plugin->vlc_player);
  }
  clear_vlc_next_media(plugin);
  plugin->completed = false;
}

bool save_screenshot(GdkPixbuf* screenshot,
                     const gchar* output_path,
                     int x,
                     int y,
                     int width,
                     int height,
                     std::string* error_message) {
  GdkPixbuf* output = screenshot;
  if (width > 0 || height > 0) {
    if (x < 0 || y < 0 || width <= 0 || height <= 0 ||
        x > gdk_pixbuf_get_width(screenshot) - width ||
        y > gdk_pixbuf_get_height(screenshot) - height) {
      *error_message = "The configured capture area is outside the screen.";
      return false;
    }
    output = gdk_pixbuf_new_subpixbuf(screenshot, x, y, width, height);
    if (output == nullptr) {
      *error_message = "Could not crop the requested screen area.";
      return false;
    }
  }

  GError* error = nullptr;
  const gboolean saved =
      gdk_pixbuf_savev(output, output_path, "png", nullptr, nullptr, &error);
  if (output != screenshot) {
    g_object_unref(output);
  }
  if (!saved) {
    *error_message = error == nullptr ? "Could not save the screenshot."
                                      : error->message;
    g_clear_error(&error);
    return false;
  }
  return true;
}

void capture_video_frame(Plugin* plugin,
                         FlMethodCall* call,
                         FlValue* arguments) {
  const gchar* output_path = get_string_argument(arguments, "outputPath");
  if (plugin->backend == Backend::kMpv) {
    respond_error(call, "unsupported_backend",
                  "Video frames must be captured by the selected player.");
    return;
  }
  if (output_path == nullptr || !g_path_is_absolute(output_path)) {
    respond_error(call, "invalid_path",
                  "An absolute output path is required.");
    return;
  }

  std::vector<uint8_t> pixels;
  uint32_t width = 0;
  uint32_t height = 0;
  if (plugin->backend == Backend::kGStreamer &&
      plugin->gstreamer_video_sink != "flutterTexture") {
    g_autoptr(GstSample) last_sample = nullptr;
    g_object_get(plugin->video_sink, "last-sample", &last_sample, nullptr);
    if (last_sample == nullptr) {
      respond_error(call, "frame_unavailable",
                    "The GStreamer sink has no decoded video frame yet.");
      return;
    }

    g_autoptr(GstCaps) rgba_caps = gst_caps_new_simple(
        "video/x-raw", "format", G_TYPE_STRING, "RGBA", nullptr);
    g_autoptr(GError) conversion_error = nullptr;
    g_autoptr(GstSample) rgba_sample = gst_video_convert_sample(
        last_sample, rgba_caps, GST_SECOND, &conversion_error);
    if (rgba_sample == nullptr) {
      respond_error(
          call, "frame_conversion_failed",
          conversion_error == nullptr
              ? "The selected GStreamer sink cannot export a CPU frame."
              : conversion_error->message);
      return;
    }

    GstVideoInfo info;
    GstVideoFrame mapped_frame;
    GstCaps* sample_caps = gst_sample_get_caps(rgba_sample);
    GstBuffer* buffer = gst_sample_get_buffer(rgba_sample);
    if (sample_caps == nullptr || buffer == nullptr ||
        !gst_video_info_from_caps(&info, sample_caps) ||
        !gst_video_frame_map(&mapped_frame, &info, buffer, GST_MAP_READ)) {
      respond_error(call, "frame_unavailable",
                    "The selected GStreamer sink returned an unmappable frame.");
      return;
    }
    width = GST_VIDEO_FRAME_WIDTH(&mapped_frame);
    height = GST_VIDEO_FRAME_HEIGHT(&mapped_frame);
    if (width > G_MAXINT / 4 || height > G_MAXINT) {
      gst_video_frame_unmap(&mapped_frame);
      respond_error(call, "frame_invalid",
                    "The decoded video frame dimensions are too large.");
      return;
    }
    pixels.resize(static_cast<size_t>(width) * height * 4);
    const auto* source = static_cast<const uint8_t*>(
        GST_VIDEO_FRAME_PLANE_DATA(&mapped_frame, 0));
    const auto stride = GST_VIDEO_FRAME_PLANE_STRIDE(&mapped_frame, 0);
    for (uint32_t row = 0; row < height; ++row) {
      std::memcpy(pixels.data() + static_cast<size_t>(row) * width * 4,
                  source + static_cast<ptrdiff_t>(row) * stride,
                  static_cast<size_t>(width) * 4);
    }
    gst_video_frame_unmap(&mapped_frame);
  } else if (!backend_texture_copy_frame(plugin->texture, &pixels, &width,
                                         &height)) {
    respond_error(call, "frame_unavailable",
                  "The native playback backend has no decoded video frame.");
    return;
  }
  if (width > G_MAXINT / 4 || height > G_MAXINT) {
    respond_error(call, "frame_invalid",
                  "The decoded video frame dimensions are too large.");
    return;
  }

  g_autoptr(GBytes) frame_bytes = g_bytes_new(pixels.data(), pixels.size());
  g_autoptr(GdkPixbuf) frame = gdk_pixbuf_new_from_bytes(
      frame_bytes, GDK_COLORSPACE_RGB, TRUE, 8, width, height, width * 4);
  if (frame == nullptr) {
    respond_error(call, "frame_invalid",
                  "The native playback backend returned an invalid frame.");
    return;
  }

  std::string error_message;
  if (!save_screenshot(frame, output_path, 0, 0, 0, 0, &error_message)) {
    respond_error(call, "frame_save_failed", error_message);
    return;
  }
  respond(call, fl_value_new_string(output_path));
}

bool copy_image_to_clipboard(const gchar* image_path,
                             std::string* error_message) {
  if (image_path == nullptr || !g_path_is_absolute(image_path)) {
    *error_message = "An absolute image path is required.";
    return false;
  }
  GError* error = nullptr;
  g_autoptr(GdkPixbuf) image = gdk_pixbuf_new_from_file(image_path, &error);
  if (image == nullptr) {
    *error_message = error == nullptr ? "Could not read the captured frame."
                                      : error->message;
    g_clear_error(&error);
    return false;
  }
  GtkClipboard* clipboard = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  if (clipboard == nullptr) {
    *error_message = "The desktop clipboard is unavailable.";
    return false;
  }
  gtk_clipboard_set_image(clipboard, image);
  gtk_clipboard_store(clipboard);
  return true;
}

void release_capture_request(CaptureRequest* request) {
  if (--request->references != 0) {
    return;
  }
  g_object_unref(request->call);
  g_object_unref(request->connection);
  g_free(request->output_path);
  g_free(request->expected_request_path);
  delete request;
}

void finish_capture_request(CaptureRequest* request) {
  if (request->finished) {
    return;
  }
  request->finished = true;
  if (request->signal_subscription != 0) {
    g_dbus_connection_signal_unsubscribe(request->connection,
                                         request->signal_subscription);
    request->signal_subscription = 0;
  }
  if (request->signal_reference_active) {
    request->signal_reference_active = false;
    release_capture_request(request);
  }
}

void respond_capture_error(FlMethodCall* call, const std::string& message) {
  respond_error(call, "capture_failed", message);
}

void save_portal_screenshot(CaptureRequest* request, const gchar* uri) {
  GFile* file = g_file_new_for_uri(uri);
  gchar* source_path = g_file_get_path(file);
  g_object_unref(file);
  if (source_path == nullptr) {
    respond_capture_error(
        request->call,
        "The desktop portal returned a screenshot that is not a local file.");
    finish_capture_request(request);
    return;
  }

  GError* error = nullptr;
  GdkPixbuf* screenshot = gdk_pixbuf_new_from_file(source_path, &error);
  g_free(source_path);
  if (screenshot == nullptr) {
    const std::string message =
        error == nullptr ? "Could not read the captured screenshot."
                         : error->message;
    g_clear_error(&error);
    respond_capture_error(request->call, message);
    finish_capture_request(request);
    return;
  }

  std::string error_message;
  const bool saved = save_screenshot(
      screenshot, request->output_path, request->x, request->y,
      request->width, request->height, &error_message);
  g_object_unref(screenshot);
  if (saved) {
    respond(request->call, fl_value_new_string(request->output_path));
  } else {
    respond_capture_error(request->call, error_message);
  }
  finish_capture_request(request);
}

void on_portal_response(GDBusConnection* connection,
                        const gchar* sender_name,
                        const gchar* object_path,
                        const gchar* interface_name,
                        const gchar* signal_name,
                        GVariant* parameters,
                        gpointer user_data) {
  static_cast<void>(connection);
  static_cast<void>(sender_name);
  static_cast<void>(object_path);
  static_cast<void>(interface_name);
  static_cast<void>(signal_name);
  auto* request = static_cast<CaptureRequest*>(user_data);
  if (request->finished) {
    return;
  }
  guint response_code = 2;
  GVariant* results = nullptr;
  g_variant_get(parameters, "(u@a{sv})", &response_code, &results);
  if (response_code != 0) {
    const std::string message = response_code == 1
                                    ? "Screen capture was cancelled."
                                    : "The desktop portal could not capture "
                                      "the screen.";
    g_variant_unref(results);
    respond_capture_error(request->call, message);
    finish_capture_request(request);
    return;
  }

  const gchar* uri = nullptr;
  const gboolean has_uri = g_variant_lookup(results, "uri", "&s", &uri);
  if (!has_uri || uri == nullptr) {
    g_variant_unref(results);
    respond_capture_error(
        request->call,
        "The desktop portal response did not contain a screenshot URI.");
    finish_capture_request(request);
    return;
  }
  gchar* uri_copy = g_strdup(uri);
  g_variant_unref(results);
  save_portal_screenshot(request, uri_copy);
  g_free(uri_copy);
}

void on_portal_request_created(GObject* object,
                               GAsyncResult* result,
                               gpointer user_data) {
  auto* request = static_cast<CaptureRequest*>(user_data);
  GError* error = nullptr;
  GVariant* response =
      g_dbus_connection_call_finish(G_DBUS_CONNECTION(object), result, &error);
  if (response == nullptr) {
    const std::string message =
        error == nullptr ? "Could not start the desktop screenshot portal."
                         : error->message;
    g_clear_error(&error);
    respond_capture_error(request->call, message);
    finish_capture_request(request);
    release_capture_request(request);
    return;
  }

  if (request->finished) {
    g_variant_unref(response);
    release_capture_request(request);
    return;
  }

  const gchar* request_path = nullptr;
  g_variant_get(response, "(&o)", &request_path);
  if (g_strcmp0(request_path, request->expected_request_path) != 0) {
    if (request->signal_subscription != 0) {
      g_dbus_connection_signal_unsubscribe(request->connection,
                                           request->signal_subscription);
    }
    request->signal_subscription = g_dbus_connection_signal_subscribe(
        request->connection, "org.freedesktop.portal.Desktop",
        "org.freedesktop.portal.Request", "Response", request_path, nullptr,
        G_DBUS_SIGNAL_FLAGS_NONE, on_portal_response, request, nullptr);
  }
  g_variant_unref(response);
  release_capture_request(request);
}

void capture_with_portal(FlMethodCall* call,
                        const gchar* output_path,
                        int x,
                        int y,
                        int width,
                        int height) {
  GError* error = nullptr;
  GDBusConnection* connection =
      g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, &error);
  if (connection == nullptr) {
    const std::string message =
        error == nullptr ? "Could not connect to the desktop session bus."
                         : error->message;
    g_clear_error(&error);
    respond_capture_error(call, message);
    return;
  }

  static std::atomic<uint64_t> next_token{1};
  gchar token[64];
  g_snprintf(token, sizeof(token), "reinplayer_%llu",
             static_cast<unsigned long long>(next_token.fetch_add(1)));
  const gchar* unique_name = g_dbus_connection_get_unique_name(connection);
  gchar* sender_component = g_strdup(unique_name == nullptr ? "" : unique_name);
  for (gchar* character = sender_component; *character != '\0'; ++character) {
    if (*character == ':' || *character == '.') {
      *character = '_';
    }
  }

  auto* request = new CaptureRequest{
      FL_METHOD_CALL(g_object_ref(call)),
      connection,
      g_strdup(output_path),
      g_strdup_printf("/org/freedesktop/portal/desktop/request/%s/%s",
                      sender_component, token),
      0,
      2,
      true,
      false,
      x,
      y,
      width,
      height,
  };
  g_free(sender_component);
  request->signal_subscription = g_dbus_connection_signal_subscribe(
      connection, "org.freedesktop.portal.Desktop",
      "org.freedesktop.portal.Request", "Response",
      request->expected_request_path, nullptr, G_DBUS_SIGNAL_FLAGS_NONE,
      on_portal_response, request, nullptr);

  GVariantBuilder options;
  g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
  g_variant_builder_add(&options, "{sv}", "interactive",
                        g_variant_new_boolean(FALSE));
  g_variant_builder_add(&options, "{sv}", "handle_token",
                        g_variant_new_string(token));
  g_dbus_connection_call(
      connection, "org.freedesktop.portal.Desktop",
      "/org/freedesktop/portal/desktop",
      "org.freedesktop.portal.Screenshot", "Screenshot",
      g_variant_new("(s@a{sv})", "", g_variant_builder_end(&options)),
      G_VARIANT_TYPE("(o)"), G_DBUS_CALL_FLAGS_NONE, -1, nullptr,
      on_portal_request_created, request);
}

PortalCaptureRequest* ref_portal_capture_request(
    PortalCaptureRequest* request) {
  ++request->references;
  return request;
}

void unref_portal_capture_request(gpointer user_data) {
  auto* request = static_cast<PortalCaptureRequest*>(user_data);
  --request->references;
  if (request->references != 0) {
    return;
  }
  if (request->call != nullptr) {
    g_object_unref(request->call);
  }
  g_clear_object(&request->connection);
  g_free(request->expected_request_path);
  g_free(request->session_handle);
  delete request;
}

gchar* portal_request_path(GDBusConnection* connection,
                           const gchar* token) {
  const gchar* unique_name = g_dbus_connection_get_unique_name(connection);
  gchar* sender_component =
      g_strdup(unique_name == nullptr ? "" : unique_name);
  for (gchar* character = sender_component; *character != '\0'; ++character) {
    if (*character == ':' || *character == '.') {
      *character = '_';
    }
  }
  gchar* request_path =
      g_strdup_printf("/org/freedesktop/portal/desktop/request/%s/%s",
                      sender_component, token);
  g_free(sender_component);
  return request_path;
}

std::string next_portal_capture_token() {
  static std::atomic<uint64_t> next_token{1};
  return "reinplayer_capture_" + std::to_string(next_token.fetch_add(1));
}

void finish_portal_capture_request(PortalCaptureRequest* request,
                                  const gchar* error_message,
                                  bool interrupted) {
  if (request->finished) {
    return;
  }
  request->finished = true;
  if (request->plugin->active_portal_capture_request == request) {
    request->plugin->active_portal_capture_request = nullptr;
  }
  if (request->signal_subscription != 0) {
    const guint subscription = request->signal_subscription;
    request->signal_subscription = 0;
    g_dbus_connection_signal_unsubscribe(request->connection, subscription);
  }
  if (error_message != nullptr) {
    if (request->session_handle != nullptr) {
      g_dbus_connection_call(
          request->connection, "org.freedesktop.portal.Desktop",
          request->session_handle, "org.freedesktop.portal.Session", "Close",
          g_variant_new("()"), nullptr, G_DBUS_CALL_FLAGS_NONE, -1, nullptr,
          nullptr, nullptr);
    } else if (request->expected_request_path != nullptr &&
               request->phase != PortalCapturePhase::kOpenPipeWireRemote) {
      g_dbus_connection_call(
          request->connection, "org.freedesktop.portal.Desktop",
          request->expected_request_path, "org.freedesktop.portal.Request",
          "Close", g_variant_new("()"), nullptr, G_DBUS_CALL_FLAGS_NONE, -1,
          nullptr, nullptr, nullptr);
    }
    respond_error(request->call,
                  interrupted ? "capture_interrupted" : "capture_failed",
                  error_message);
  } else {
    respond(request->call, fl_value_new_bool(true));
  }
  unref_portal_capture_request(request);
}

void on_live_capture_portal_response(GDBusConnection* connection,
                                     const gchar* sender_name,
                                     const gchar* object_path,
                                     const gchar* interface_name,
                                     const gchar* signal_name,
                                     GVariant* parameters,
                                     gpointer user_data) {
  static_cast<void>(sender_name);
  static_cast<void>(object_path);
  static_cast<void>(interface_name);
  static_cast<void>(signal_name);
  auto* request = ref_portal_capture_request(
      static_cast<PortalCaptureRequest*>(user_data));
  if (request->finished) {
    unref_portal_capture_request(request);
    return;
  }

  const PortalCapturePhase phase = request->phase;
  const guint subscription = request->signal_subscription;
  request->signal_subscription = 0;
  if (subscription != 0) {
    g_dbus_connection_signal_unsubscribe(connection, subscription);
  }

  guint response_code = 2;
  GVariant* results = nullptr;
  g_variant_get(parameters, "(u@a{sv})", &response_code, &results);
  if (response_code != 0) {
    const gchar* message =
        response_code == 1
            ? "Live screen capture was cancelled."
            : "The desktop portal could not start live screen capture.";
    g_variant_unref(results);
    finish_portal_capture_request(request, message, response_code == 1);
    unref_portal_capture_request(request);
    return;
  }

  if (phase == PortalCapturePhase::kCreateSession) {
    const gchar* session_handle = nullptr;
    if (!g_variant_lookup(results, "session_handle", "&o",
                          &session_handle) ||
        session_handle == nullptr) {
      g_variant_unref(results);
      finish_portal_capture_request(
          request, "The desktop portal did not create a screen capture session.");
      unref_portal_capture_request(request);
      return;
    }
    request->session_handle = g_strdup(session_handle);
    g_variant_unref(results);

    GVariantBuilder options;
    g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
    g_variant_builder_add(&options, "{sv}", "types",
                          g_variant_new_uint32(request->pip.enabled ? 1 : 3));
    g_variant_builder_add(&options, "{sv}", "multiple",
                          g_variant_new_boolean(FALSE));
    g_variant_builder_add(&options, "{sv}", "cursor_mode",
                          g_variant_new_uint32(request->include_cursor ? 2 : 1));
    const std::string handle_token = next_portal_capture_token();
    g_variant_builder_add(&options, "{sv}", "handle_token",
                          g_variant_new_string(handle_token.c_str()));
    send_portal_capture_request(
        request, PortalCapturePhase::kSelectSources,
        "org.freedesktop.portal.ScreenCast", "SelectSources",
        g_variant_new("(o@a{sv})", request->session_handle,
                      g_variant_builder_end(&options)),
        handle_token.c_str());
  } else if (phase == PortalCapturePhase::kSelectSources) {
    g_variant_unref(results);
    GVariantBuilder options;
    g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
    const std::string handle_token = next_portal_capture_token();
    g_variant_builder_add(&options, "{sv}", "handle_token",
                          g_variant_new_string(handle_token.c_str()));
    send_portal_capture_request(
        request, PortalCapturePhase::kStart,
        "org.freedesktop.portal.ScreenCast", "Start",
        g_variant_new("(os@a{sv})", request->session_handle, "",
                      g_variant_builder_end(&options)),
        handle_token.c_str());
  } else if (phase == PortalCapturePhase::kStart) {
    GVariant* streams =
        g_variant_lookup_value(results, "streams", G_VARIANT_TYPE("a(ua{sv})"));
    g_variant_unref(results);
    if (streams == nullptr) {
      finish_portal_capture_request(
          request, "The desktop portal returned no PipeWire screen stream.");
      unref_portal_capture_request(request);
      return;
    }
    GVariantIter iterator;
    GVariant* properties = nullptr;
    g_variant_iter_init(&iterator, streams);
    const gboolean has_stream = g_variant_iter_next(
        &iterator, "(u@a{sv})", &request->node_id, &properties);
    gboolean has_position = FALSE;
    gboolean has_size = FALSE;
    if (properties != nullptr && request->pip.enabled) {
      has_position = g_variant_lookup(properties, "position", "(ii)",
                                      &request->display_x, &request->display_y);
      has_size =
          g_variant_lookup(properties, "size", "(ii)", &request->display_width,
                           &request->display_height);
    }
    if (properties != nullptr) {
      g_variant_unref(properties);
    }
    g_variant_unref(streams);
    if (!has_stream || request->node_id == 0) {
      finish_portal_capture_request(
          request, "The desktop portal returned an invalid PipeWire node.");
      unref_portal_capture_request(request);
      return;
    }
    if (request->pip.enabled &&
        (!has_position || !has_size || request->display_width <= 0 ||
         request->display_height <= 0)) {
      finish_portal_capture_request(
          request,
          "The desktop portal did not provide monitor position and size, "
          "which are required to map saved live PIP areas.");
      unref_portal_capture_request(request);
      return;
    }

    request->phase = PortalCapturePhase::kOpenPipeWireRemote;
    auto* method_call = new PortalCaptureMethodCall{
        ref_portal_capture_request(request),
        PortalCapturePhase::kOpenPipeWireRemote,
    };
    GVariantBuilder options;
    g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
    g_dbus_connection_call_with_unix_fd_list(
        request->connection, "org.freedesktop.portal.Desktop",
        "/org/freedesktop/portal/desktop",
        "org.freedesktop.portal.ScreenCast", "OpenPipeWireRemote",
        g_variant_new("(o@a{sv})", request->session_handle,
                      g_variant_builder_end(&options)),
        G_VARIANT_TYPE("(h)"), G_DBUS_CALL_FLAGS_NONE, -1, nullptr, nullptr,
        on_live_capture_pipewire_remote_opened, method_call);
  }
  unref_portal_capture_request(request);
}

void subscribe_live_capture_portal_response(
    PortalCaptureRequest* request,
    const gchar* request_path) {
  g_free(request->expected_request_path);
  request->expected_request_path = g_strdup(request_path);
  request->signal_subscription = g_dbus_connection_signal_subscribe(
      request->connection, "org.freedesktop.portal.Desktop",
      "org.freedesktop.portal.Request", "Response", request_path, nullptr,
      G_DBUS_SIGNAL_FLAGS_NONE, on_live_capture_portal_response,
      ref_portal_capture_request(request), unref_portal_capture_request);
}

void on_live_capture_portal_request_created(GObject* object,
                                            GAsyncResult* result,
                                            gpointer user_data) {
  auto* method_call = static_cast<PortalCaptureMethodCall*>(user_data);
  auto* request = method_call->request;
  GError* error = nullptr;
  GVariant* response =
      g_dbus_connection_call_finish(G_DBUS_CONNECTION(object), result, &error);
  if (!request->finished && request->phase == method_call->phase) {
    if (response == nullptr) {
      const std::string message =
          error == nullptr
              ? "Could not start the desktop screen capture portal."
              : error->message;
      finish_portal_capture_request(request, message.c_str());
    } else {
      const gchar* request_path = nullptr;
      g_variant_get(response, "(&o)", &request_path);
      if (g_strcmp0(request_path, request->expected_request_path) != 0) {
        const guint subscription = request->signal_subscription;
        request->signal_subscription = 0;
        if (subscription != 0) {
          g_dbus_connection_signal_unsubscribe(request->connection,
                                               subscription);
        }
        subscribe_live_capture_portal_response(request, request_path);
      }
    }
  }
  if (response != nullptr) {
    g_variant_unref(response);
  }
  g_clear_error(&error);
  unref_portal_capture_request(request);
  delete method_call;
}

void send_portal_capture_request(PortalCaptureRequest* request,
                                 PortalCapturePhase phase,
                                 const gchar* interface_name,
                                 const gchar* method_name,
                                 GVariant* parameters,
                                 const gchar* handle_token) {
  request->phase = phase;
  gchar* request_path =
      portal_request_path(request->connection, handle_token);
  subscribe_live_capture_portal_response(request, request_path);
  g_free(request_path);

  auto* method_call = new PortalCaptureMethodCall{
      ref_portal_capture_request(request), phase};
  g_dbus_connection_call(
      request->connection, "org.freedesktop.portal.Desktop",
      "/org/freedesktop/portal/desktop", interface_name, method_name,
      parameters, G_VARIANT_TYPE("(o)"), G_DBUS_CALL_FLAGS_NONE, -1, nullptr,
      on_live_capture_portal_request_created, method_call);
}

void on_live_capture_pipewire_remote_opened(GObject* object,
                                            GAsyncResult* result,
                                            gpointer user_data) {
  auto* method_call = static_cast<PortalCaptureMethodCall*>(user_data);
  auto* request = method_call->request;
  GUnixFDList* output_fds = nullptr;
  GError* error = nullptr;
  GVariant* response = g_dbus_connection_call_with_unix_fd_list_finish(
      G_DBUS_CONNECTION(object), &output_fds, result, &error);
  if (request->finished) {
    if (response != nullptr) g_variant_unref(response);
    if (output_fds != nullptr) g_object_unref(output_fds);
    g_clear_error(&error);
    unref_portal_capture_request(request);
    delete method_call;
    return;
  }
  if (response == nullptr || output_fds == nullptr) {
    const std::string message =
        error == nullptr
            ? "The desktop portal did not provide a PipeWire connection."
            : error->message;
    finish_portal_capture_request(request, message.c_str());
  } else {
    gint handle = -1;
    g_variant_get(response, "(h)", &handle);
    const gint pipewire_fd = g_unix_fd_list_get(output_fds, handle, &error);
    if (pipewire_fd < 0) {
      const std::string message =
          error == nullptr ? "Could not access the portal PipeWire connection."
                           : error->message;
      finish_portal_capture_request(request, message.c_str());
    } else {
      std::string pipeline_error;
      const bool pipeline_created =
          request->pip.enabled
              ? create_live_screen_pip_capture_pipeline(
                    request->plugin, pipewire_fd, request->node_id,
                    request->frame_rate, request->smoothing_sigma,
                    request->display_x, request->display_y,
                    request->display_width, request->display_height,
                    request->pip, &pipeline_error)
              : request->split
              ? create_live_screen_split_capture_pipeline(
                    request->plugin, pipewire_fd, request->node_id,
                    request->frame_rate, request->smoothing_sigma,
                    request->display_width, request->display_height,
                    &pipeline_error)
              : create_live_screen_capture_pipeline(
                    request->plugin, pipewire_fd, request->node_id,
                    request->frame_rate, request->smoothing_sigma,
                    &pipeline_error);
      close(pipewire_fd);
      if (!pipeline_created) {
        finish_portal_capture_request(request, pipeline_error.c_str());
      } else {
        request->plugin->live_capture_connection =
            G_DBUS_CONNECTION(g_object_ref(request->connection));
        request->plugin->live_capture_session_handle =
            g_strdup(request->session_handle);
        finish_portal_capture_request(request, nullptr);
      }
    }
  }
  if (response != nullptr) g_variant_unref(response);
  if (output_fds != nullptr) g_object_unref(output_fds);
  g_clear_error(&error);
  unref_portal_capture_request(request);
  delete method_call;
}

void start_live_screen_capture(FlMethodCall* call,
                               Plugin* plugin,
                               int frame_rate,
                               double smoothing_sigma,
                               bool include_cursor,
                               bool split,
                               const LivePipCaptureOptions& pip) {
  if (plugin->backend != Backend::kGStreamer) {
    respond_error(call, "unsupported_backend",
                  "Live desktop capture requires the GStreamer backend.");
    return;
  }
  stop_native_player(plugin);

  GError* error = nullptr;
  GDBusConnection* connection =
      g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, &error);
  if (connection == nullptr) {
    const std::string message =
        error == nullptr ? "Could not connect to the desktop session bus."
                         : error->message;
    g_clear_error(&error);
    respond_capture_error(call, message);
    return;
  }

  auto* request = new PortalCaptureRequest{
      plugin, FL_METHOD_CALL(g_object_ref(call)), connection};
  request->pip = pip;
  request->frame_rate = frame_rate;
  request->smoothing_sigma = smoothing_sigma;
  request->include_cursor = include_cursor;
  request->split = split;
  plugin->active_portal_capture_request = request;
  static std::atomic<uint64_t> next_session_token{1};
  gchar session_token[64];
  g_snprintf(session_token, sizeof(session_token), "reinplayer_session_%llu",
             static_cast<unsigned long long>(
                 next_session_token.fetch_add(1)));
  GVariantBuilder options;
  g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
  const std::string handle_token = next_portal_capture_token();
  g_variant_builder_add(&options, "{sv}", "session_handle_token",
                        g_variant_new_string(session_token));
  g_variant_builder_add(&options, "{sv}", "handle_token",
                        g_variant_new_string(handle_token.c_str()));
  send_portal_capture_request(
      request, PortalCapturePhase::kCreateSession,
      "org.freedesktop.portal.ScreenCast", "CreateSession",
      g_variant_new("(@a{sv})", g_variant_builder_end(&options)),
      handle_token.c_str());
}

void capture_screen(FlMethodCall* call, FlValue* arguments) {
  const gchar* output_path = get_string_argument(arguments, "outputPath");
  if (output_path == nullptr || *output_path == '\0') {
    respond_capture_error(call, "A screenshot output path is required.");
    return;
  }
  const int x = static_cast<int>(get_number_argument(arguments, "x", 0));
  const int y = static_cast<int>(get_number_argument(arguments, "y", 0));
  const int width =
      static_cast<int>(get_number_argument(arguments, "width", 0));
  const int height =
      static_cast<int>(get_number_argument(arguments, "height", 0));

  GdkDisplay* display = gdk_display_get_default();
  const gchar* display_name =
      display == nullptr ? nullptr : gdk_display_get_name(display);
  if (display_name != nullptr &&
      g_str_has_prefix(display_name, "wayland")) {
    capture_with_portal(call, output_path, x, y, width, height);
    return;
  }

  GdkWindow* root_window = gdk_get_default_root_window();
  if (root_window == nullptr) {
    respond_capture_error(
        call, "The desktop cannot be captured by this display backend.");
    return;
  }
  GdkPixbuf* screenshot = gdk_pixbuf_get_from_window(
      root_window, 0, 0, gdk_window_get_width(root_window),
      gdk_window_get_height(root_window));
  if (screenshot == nullptr) {
    respond_capture_error(call, "Could not capture the desktop image.");
    return;
  }

  std::string error_message;
  const bool saved = save_screenshot(
      screenshot, output_path, x, y, width, height, &error_message);
  g_object_unref(screenshot);
  if (saved) {
    respond(call, fl_value_new_string(output_path));
  } else {
    respond_capture_error(call, error_message);
  }
}

struct ScreenSaverEndpoint {
  ScreenSaverInhibitService service;
  const char* bus_name;
  const char* object_path;
  const char* interface_name;
  bool uses_gnome_signature;
};

constexpr ScreenSaverEndpoint kScreenSaverEndpoints[] = {
    {ScreenSaverInhibitService::kFreedesktop,
     "org.freedesktop.ScreenSaver",
     "/org/freedesktop/ScreenSaver",
     "org.freedesktop.ScreenSaver",
     false},
    {ScreenSaverInhibitService::kGnome,
     "org.gnome.SessionManager",
     "/org/gnome/SessionManager",
     "org.gnome.SessionManager",
     true},
    {ScreenSaverInhibitService::kKde,
     "org.freedesktop.PowerManagement.Inhibit",
     "/org/freedesktop/PowerManagement/Inhibit",
     "org.freedesktop.PowerManagement.Inhibit",
     false},
};

const ScreenSaverEndpoint* screen_saver_endpoint(
    ScreenSaverInhibitService service) {
  for (const auto& endpoint : kScreenSaverEndpoints) {
    if (endpoint.service == service) {
      return &endpoint;
    }
  }
  return nullptr;
}

bool set_screen_saver_inhibited(Plugin* plugin,
                                bool inhibited,
                                std::string* error_message) {
  if (inhibited && plugin->screen_saver_cookie != 0) {
    return true;
  }
  if (!inhibited && plugin->screen_saver_cookie == 0) {
    return true;
  }

  g_autoptr(GError) connection_error = nullptr;
  g_autoptr(GDBusConnection) connection =
      g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, &connection_error);
  if (connection == nullptr) {
    if (error_message != nullptr) {
      *error_message = connection_error == nullptr
                           ? "The desktop session bus is unavailable."
                           : connection_error->message;
    }
    return false;
  }

  if (!inhibited) {
    const auto* endpoint =
        screen_saver_endpoint(plugin->screen_saver_service);
    if (endpoint == nullptr) {
      if (error_message != nullptr) {
        *error_message = "The screen saver inhibition service is unknown.";
      }
      return false;
    }

    g_autoptr(GError) call_error = nullptr;
    g_autoptr(GVariant) result = g_dbus_connection_call_sync(
        connection, endpoint->bus_name, endpoint->object_path,
        endpoint->interface_name, "UnInhibit",
        g_variant_new("(u)", plugin->screen_saver_cookie),
        G_VARIANT_TYPE("()"), G_DBUS_CALL_FLAGS_NONE, 2000, nullptr,
        &call_error);
    if (result == nullptr) {
      if (error_message != nullptr) {
        *error_message = call_error == nullptr
                             ? "The desktop could not release screen saver "
                               "inhibition."
                             : call_error->message;
      }
      return false;
    }

    plugin->screen_saver_cookie = 0;
    plugin->screen_saver_service = ScreenSaverInhibitService::kNone;
    return true;
  }

  std::string last_error = "No supported desktop screen saver service was "
                           "available.";
  for (const auto& endpoint : kScreenSaverEndpoints) {
    GError* call_error = nullptr;
    GVariant* parameters = endpoint.uses_gnome_signature
                               ? g_variant_new("(susu)", "ReinPlayer", 0u,
                                               "Media playback", 0u)
                               : g_variant_new("(ss)", "ReinPlayer",
                                               "Media playback");
    GVariant* result = g_dbus_connection_call_sync(
        connection, endpoint.bus_name, endpoint.object_path,
        endpoint.interface_name, "Inhibit", parameters,
        G_VARIANT_TYPE("(u)"), G_DBUS_CALL_FLAGS_NONE, 2000, nullptr,
        &call_error);
    if (result != nullptr) {
      guint cookie = 0;
      g_variant_get(result, "(u)", &cookie);
      g_variant_unref(result);
      if (cookie == 0) {
        last_error =
            "The desktop returned an invalid screen saver inhibition token.";
        continue;
      }
      plugin->screen_saver_service = endpoint.service;
      plugin->screen_saver_cookie = cookie;
      return true;
    }
    if (call_error != nullptr) {
      last_error = call_error->message;
      g_error_free(call_error);
    }
  }

  if (error_message != nullptr) {
    *error_message = last_error;
  }
  return false;
}

void destroy_plugin(gpointer user_data) {
  auto* plugin = static_cast<Plugin*>(user_data);
  std::string screen_saver_error;
  if (!set_screen_saver_inhibited(plugin, false, &screen_saver_error)) {
    g_warning("Could not release desktop screen saver inhibition: %s",
              screen_saver_error.c_str());
  }
  stop_native_player(plugin);
  if (plugin->vlc_event_manager != nullptr) {
    libvlc_event_detach(plugin->vlc_event_manager,
                        libvlc_MediaPlayerMediaChanged,
                        on_vlc_media_player_event, plugin);
    libvlc_event_detach(plugin->vlc_event_manager,
                        libvlc_MediaPlayerEncounteredError,
                        on_vlc_media_player_event, plugin);
  }
  if (plugin->vlc_list_player != nullptr) {
    libvlc_media_list_player_set_media_list(plugin->vlc_list_player, nullptr);
    libvlc_media_list_player_release(plugin->vlc_list_player);
  }
  if (plugin->vlc_media_list != nullptr) {
    libvlc_media_list_release(plugin->vlc_media_list);
  }
  if (plugin->vlc_player != nullptr) {
    libvlc_media_player_release(plugin->vlc_player);
  }
  if (plugin->vlc_instance != nullptr) {
    libvlc_release(plugin->vlc_instance);
  }
  if (plugin->texture != nullptr) {
    fl_texture_registrar_unregister_texture(
        plugin->texture_registrar, FL_TEXTURE(plugin->texture));
    g_object_unref(plugin->texture);
  }
  if (plugin->texture_registrar != nullptr) {
    g_object_unref(plugin->texture_registrar);
  }
  if (plugin->channel != nullptr) {
    g_object_unref(plugin->channel);
  }
  delete plugin;
}

void respond_native_file_dialog(FlMethodCall* call,
                                GtkFileChooserNative* dialog,
                                bool allow_multiple,
                                bool directory,
                                const gchar* selected_name) {
  if (directory) {
    gtk_file_chooser_set_action(GTK_FILE_CHOOSER(dialog),
                                GTK_FILE_CHOOSER_ACTION_SELECT_FOLDER);
  } else if (selected_name != nullptr) {
    gtk_file_chooser_set_action(GTK_FILE_CHOOSER(dialog),
                                GTK_FILE_CHOOSER_ACTION_SAVE);
    gtk_file_chooser_set_do_overwrite_confirmation(
        GTK_FILE_CHOOSER(dialog), TRUE);
    gtk_file_chooser_set_current_name(GTK_FILE_CHOOSER(dialog),
                                      selected_name);
  } else {
    gtk_file_chooser_set_action(GTK_FILE_CHOOSER(dialog),
                                GTK_FILE_CHOOSER_ACTION_OPEN);
  }
  gtk_file_chooser_set_select_multiple(
      GTK_FILE_CHOOSER(dialog), allow_multiple);

  gint response = gtk_native_dialog_run(GTK_NATIVE_DIALOG(dialog));
  if (response != GTK_RESPONSE_ACCEPT) {
    g_object_unref(dialog);
    respond(call, fl_value_new_null());
    return;
  }

  if (selected_name != nullptr || directory) {
    g_autofree gchar* path =
        gtk_file_chooser_get_filename(GTK_FILE_CHOOSER(dialog));
    g_object_unref(dialog);
    respond(call,
            path == nullptr ? fl_value_new_null()
                            : fl_value_new_string(path));
    return;
  }

  g_autoptr(FlValue) result = fl_value_new_list();
  GSList* filenames =
      gtk_file_chooser_get_filenames(GTK_FILE_CHOOSER(dialog));
  for (GSList* item = filenames; item != nullptr; item = item->next) {
    gchar* filename = static_cast<gchar*>(item->data);
    fl_value_append_take(result, fl_value_new_string(filename));
  }
  g_slist_free_full(filenames, g_free);
  g_object_unref(dialog);
  respond(call, fl_value_ref(result));
}

GtkWindow* native_plugin_window(Plugin* plugin) {
  GtkWidget* top_level =
      gtk_widget_get_toplevel(GTK_WIDGET(plugin->view));
  return GTK_IS_WINDOW(top_level) ? GTK_WINDOW(top_level) : nullptr;
}

void on_method_call(FlMethodChannel* channel,
                    FlMethodCall* call,
                    gpointer user_data) {
  static_cast<void>(channel);
  auto* plugin = static_cast<Plugin*>(user_data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* arguments = fl_method_call_get_args(call);

  GtkWindow* window = native_plugin_window(plugin);
  if (window != nullptr) {
    if (g_strcmp0(method, "setWindowSize") == 0) {
      const int width = static_cast<int>(get_number_argument(arguments, "width", 1280));
      const int height = static_cast<int>(get_number_argument(arguments, "height", 720));
      gtk_window_resize(window, width, height);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "setWindowMinimumSize") == 0) {
      const int width = static_cast<int>(get_number_argument(arguments, "width", 320));
      const int height = static_cast<int>(get_number_argument(arguments, "height", 240));
      GdkGeometry geometry{};
      geometry.min_width = width;
      geometry.min_height = height;
      gtk_window_set_geometry_hints(window, nullptr, &geometry,
                                    GDK_HINT_MIN_SIZE);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "showWindow") == 0) {
      gtk_widget_show(GTK_WIDGET(window));
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "hideWindow") == 0) {
      gtk_widget_hide(GTK_WIDGET(window));
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "closeWindow") == 0) {
      gtk_window_close(window);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "focusWindow") == 0) {
      gtk_window_present(window);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "maximizeWindow") == 0) {
      gtk_window_maximize(window);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "unmaximizeWindow") == 0) {
      gtk_window_unmaximize(window);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "minimizeWindow") == 0) {
      gtk_window_iconify(window);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "restoreWindow") == 0) {
      gtk_window_deiconify(window);
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "setWindowFullScreen") == 0) {
      if (get_bool_argument(arguments, "fullScreen")) {
        gtk_window_fullscreen(window);
      } else {
        gtk_window_unfullscreen(window);
      }
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "setWindowAlwaysOnTop") == 0) {
      gtk_window_set_keep_above(
          window, get_bool_argument(arguments, "alwaysOnTop"));
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "isWindowMaximized") == 0 ||
        g_strcmp0(method, "isWindowMinimized") == 0 ||
        g_strcmp0(method, "isWindowFullScreen") == 0) {
      GdkWindow* gdk_window =
          gtk_widget_get_window(GTK_WIDGET(window));
      bool state = false;
      if (gdk_window != nullptr) {
        GdkWindowState window_state =
            gdk_window_get_state(gdk_window);
        if (g_strcmp0(method, "isWindowMaximized") == 0) {
          state = (window_state & GDK_WINDOW_STATE_MAXIMIZED) != 0;
        } else if (g_strcmp0(method, "isWindowMinimized") == 0) {
          state = (window_state & GDK_WINDOW_STATE_ICONIFIED) != 0;
        } else {
          state = (window_state & GDK_WINDOW_STATE_FULLSCREEN) != 0;
        }
      }
      respond(call, fl_value_new_bool(state));
      return;
    }
    if (g_strcmp0(method, "setWindowPosition") == 0 ||
        g_strcmp0(method, "setWindowBounds") == 0) {
      const int x = static_cast<int>(get_number_argument(arguments, "x", 0));
      const int y = static_cast<int>(get_number_argument(arguments, "y", 0));
      gtk_window_move(window, x, y);
      if (g_strcmp0(method, "setWindowBounds") == 0) {
        const int width =
            static_cast<int>(get_number_argument(arguments, "width", 1280));
        const int height =
            static_cast<int>(get_number_argument(arguments, "height", 720));
        gtk_window_resize(window, width, height);
      }
      respond(call, fl_value_new_null());
      return;
    }
    if (g_strcmp0(method, "getWindowSize") == 0 ||
        g_strcmp0(method, "getWindowBounds") == 0) {
      gint width = 0;
      gint height = 0;
      gint x = 0;
      gint y = 0;
      gtk_window_get_size(window, &width, &height);
      gtk_window_get_position(window, &x, &y);
      g_autoptr(FlValue) result = fl_value_new_map();
      fl_value_set(result, fl_value_new_string("width"),
                   fl_value_new_int(width));
      fl_value_set(result, fl_value_new_string("height"),
                   fl_value_new_int(height));
      if (g_strcmp0(method, "getWindowBounds") == 0) {
        fl_value_set(result, fl_value_new_string("x"),
                     fl_value_new_int(x));
        fl_value_set(result, fl_value_new_string("y"),
                     fl_value_new_int(y));
      }
      respond(call, fl_value_ref(result));
      return;
    }
    if (g_strcmp0(method, "getWorkArea") == 0 ||
        g_strcmp0(method, "getDisplays") == 0) {
      GdkScreen* screen = gtk_window_get_screen(window);
      GdkWindow* gdk_window = gtk_widget_get_window(GTK_WIDGET(window));
      GdkDisplay* display =
          gdk_window == nullptr
              ? gdk_screen_get_display(screen)
              : gdk_window_get_display(gdk_window);
      GdkMonitor* monitor =
          gdk_window == nullptr
              ? gdk_display_get_monitor(display, 0)
              : gdk_display_get_monitor_at_window(display, gdk_window);
      gint monitor_count =
          gdk_display_get_n_monitors(display);
      g_autoptr(FlValue) result =
          g_strcmp0(method, "getDisplays") == 0
              ? fl_value_new_list()
              : fl_value_new_map();
      if (g_strcmp0(method, "getDisplays") == 0) {
        for (gint index = 0; index < monitor_count; ++index) {
          GdkRectangle geometry{};
          GdkRectangle work{};
          GdkMonitor* current_monitor =
              gdk_display_get_monitor(display, index);
          gdk_monitor_get_geometry(current_monitor, &geometry);
          gdk_monitor_get_workarea(current_monitor, &work);
          g_autoptr(FlValue) display = fl_value_new_map();
          fl_value_set(display, fl_value_new_string("x"),
                       fl_value_new_int(work.x));
          fl_value_set(display, fl_value_new_string("y"),
                       fl_value_new_int(work.y));
          fl_value_set(display, fl_value_new_string("width"),
                       fl_value_new_int(work.width));
          fl_value_set(display, fl_value_new_string("height"),
                       fl_value_new_int(work.height));
          fl_value_set(display, fl_value_new_string("workWidth"),
                       fl_value_new_int(work.width));
          fl_value_set(display, fl_value_new_string("workHeight"),
                       fl_value_new_int(work.height));
          fl_value_append_take(result, fl_value_ref(display));
        }
      } else {
        GdkRectangle work{};
        gdk_monitor_get_workarea(monitor, &work);
        fl_value_set(result, fl_value_new_string("x"),
                     fl_value_new_int(work.x));
        fl_value_set(result, fl_value_new_string("y"),
                     fl_value_new_int(work.y));
        fl_value_set(result, fl_value_new_string("width"),
                     fl_value_new_int(work.width));
        fl_value_set(result, fl_value_new_string("height"),
                     fl_value_new_int(work.height));
      }
      respond(call, fl_value_ref(result));
      return;
    }
    if (g_strcmp0(method, "startWindowMove") == 0) {
      GdkWindow* gdk_window =
          gtk_widget_get_window(GTK_WIDGET(window));
      if (gdk_window != nullptr) {
        gdk_window_begin_move_drag(gdk_window,
                                   GDK_BUTTON_PRIMARY,
                                   0,
                                   0,
                                   GDK_CURRENT_TIME);
      }
      respond(call, fl_value_new_null());
      return;
    }
  }

  if (g_strcmp0(method, "pickFiles") == 0 ||
      g_strcmp0(method, "pickDirectory") == 0 ||
      g_strcmp0(method, "saveFile") == 0) {
    GtkWidget* top_level =
        gtk_widget_get_toplevel(GTK_WIDGET(plugin->view));
    GtkWindow* parent =
        GTK_IS_WINDOW(top_level) ? GTK_WINDOW(top_level) : nullptr;
    const gchar* title =
        get_string_argument(arguments, "dialogTitle");
    const gboolean directory =
        g_strcmp0(method, "pickDirectory") == 0;
    const gchar* selected_name =
        g_strcmp0(method, "saveFile") == 0
            ? get_string_argument(arguments, "fileName")
            : nullptr;
    if (title == nullptr) {
      title = directory ? "Select Directory"
                        : selected_name != nullptr ? "Save File"
                                                   : "Open File";
    }

    GtkFileChooserNative* dialog = gtk_file_chooser_native_new(
        title,
        parent,
        selected_name != nullptr ? GTK_FILE_CHOOSER_ACTION_SAVE
                                 : directory
                                     ? GTK_FILE_CHOOSER_ACTION_SELECT_FOLDER
                                     : GTK_FILE_CHOOSER_ACTION_OPEN,
        "Open",
        "Cancel");

    const gchar* initial_directory =
        get_string_argument(arguments, "initialDirectory");
    if (initial_directory != nullptr && *initial_directory != '\0') {
      gtk_file_chooser_set_current_folder(
          GTK_FILE_CHOOSER(dialog), initial_directory);
    }

    if (selected_name != nullptr) {
      gtk_file_chooser_set_current_name(
          GTK_FILE_CHOOSER(dialog), selected_name);
      gtk_file_chooser_set_do_overwrite_confirmation(
          GTK_FILE_CHOOSER(dialog), TRUE);
    }

    FlValue* extensions =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "allowedExtensions");
    if (extensions != nullptr &&
        fl_value_get_type(extensions) == FL_VALUE_TYPE_LIST &&
        fl_value_get_length(extensions) > 0) {
      g_autoptr(GtkFileFilter) filter = gtk_file_filter_new();
      gtk_file_filter_set_name(filter, "Selected file types");
      for (size_t index = 0;
           index < fl_value_get_length(extensions);
           ++index) {
        FlValue* extension =
            fl_value_get_list_value(extensions, index);
        if (fl_value_get_type(extension) == FL_VALUE_TYPE_STRING) {
          g_autofree gchar* pattern =
              g_strdup_printf("*.%s", fl_value_get_string(extension));
          gtk_file_filter_add_pattern(filter, pattern);
        }
      }
      gtk_file_chooser_add_filter(GTK_FILE_CHOOSER(dialog), filter);
    }

    respond_native_file_dialog(
        call,
        dialog,
        get_bool_argument(arguments, "allowMultiple"),
        directory,
        selected_name);
    return;
  }

  if (g_strcmp0(method, "initialize") == 0) {
    respond(call, fl_value_new_int(
                      fl_texture_get_id(FL_TEXTURE(plugin->texture))));
    return;
  }
  if (g_strcmp0(method, "setScreenSaverInhibited") == 0) {
    FlValue* inhibited_value =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "inhibited");
    if (inhibited_value == nullptr ||
        fl_value_get_type(inhibited_value) != FL_VALUE_TYPE_BOOL) {
      respond_error(call, "invalid_screen_saver_state",
                    "A boolean screen saver inhibition state is required.");
      return;
    }
    std::string error_message;
    if (!set_screen_saver_inhibited(
            plugin, fl_value_get_bool(inhibited_value), &error_message)) {
      respond_error(call, "screen_saver_inhibit_failed",
                    error_message.c_str());
      return;
    }
    respond(call, fl_value_new_null());
    return;
  }
  if (g_strcmp0(method, "moveToTrash") == 0) {
    const gchar* location = get_string_argument(arguments, "location");
    if (location == nullptr || location[0] == '\0' ||
        !g_path_is_absolute(location)) {
      respond_error(call, "invalid_path",
                    "An absolute local file path is required.");
      return;
    }
    g_autoptr(GFile) file = g_file_new_for_path(location);
    g_autoptr(GError) error = nullptr;
    if (!g_file_trash(file, nullptr, &error)) {
      respond_error(call, "trash_failed",
                    error == nullptr ? "Could not move the file to Trash."
                                     : error->message);
      return;
    }
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "captureScreen") == 0) {
    capture_screen(call, arguments);
    return;
  }
  if (g_strcmp0(method, "setVideoShaderStack") == 0) {
    FlValue* fragments_value =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "fragments");
    FlValue* stage_value =
        arguments == nullptr ? nullptr
                             : fl_value_lookup_string(arguments, "stage");
    if (stage_value != nullptr &&
        fl_value_get_type(stage_value) != FL_VALUE_TYPE_STRING) {
      respond_error(call, "invalid_video_shader_stack",
                    "The optional shader stage must be a string.");
      return;
    }
    const gchar* stage =
        stage_value == nullptr ? nullptr : fl_value_get_string(stage_value);
    const bool post_resize_stage =
        stage != nullptr && g_strcmp0(stage, "postResize") == 0;
    if (fragments_value == nullptr ||
        fl_value_get_type(fragments_value) != FL_VALUE_TYPE_LIST) {
      respond_error(call, "invalid_video_shader_stack",
                    "A list of GLSL fragments is required.");
      return;
    }
    if (stage != nullptr && !post_resize_stage) {
      respond_error(call, "invalid_video_shader_stack",
                    "Choose the postResize shader stage or omit the stage.");
      return;
    }
    const size_t count = fl_value_get_length(fragments_value);
    if (count > 16 || (count == 0 && !post_resize_stage)) {
      respond_error(
          call, "invalid_video_shader_stack",
          post_resize_stage
              ? "A post-resize shader stack can contain at most 16 fragments."
              : "A shader stack must contain between 1 and 16 fragments.");
      return;
    }
    std::vector<std::string> fragments;
    size_t total_bytes = 0;
    for (size_t index = 0; index < count; ++index) {
      FlValue* fragment_value =
          fl_value_get_list_value(fragments_value, index);
      if (fragment_value == nullptr ||
          fl_value_get_type(fragment_value) != FL_VALUE_TYPE_STRING) {
        respond_error(call, "invalid_video_shader_stack",
                      "Every shader stack item must be a GLSL string.");
        return;
      }
      const gchar* fragment = fl_value_get_string(fragment_value);
      const size_t fragment_length =
          fragment == nullptr ? 0 : std::strlen(fragment);
      if (fragment_length == 0 || fragment_length > 262144 ||
          fragment_length > 4194304 - total_bytes) {
        respond_error(call, "invalid_video_shader_stack",
                      "Each GLSL fragment is limited to 256 KiB and the "
                      "stack to 4 MiB.");
        return;
      }
      total_bytes += fragment_length;
      fragments.emplace_back(fragment);
    }
    if (plugin->pipeline != nullptr) {
      respond_error(
          call,
          post_resize_stage ? "video_post_resize_shader_in_use"
                            : "video_shader_in_use",
          post_resize_stage
              ? "Stop playback before changing the post-resize GLSL shader "
                "stack."
              : "Stop playback before changing the GLSL shader stack.");
    } else if (post_resize_stage) {
      plugin->gstreamer_video_post_resize_shader_fragments =
          std::move(fragments);
      respond(call, fl_value_new_bool(true));
    } else {
      plugin->gstreamer_video_shader = "stack";
      plugin->gstreamer_video_shader_fragment.clear();
      plugin->gstreamer_video_shader_fragments = std::move(fragments);
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setVideoShader") == 0) {
    const gchar* shader = get_string_argument(arguments, "shader");
    const gchar* fragment = get_string_argument(arguments, "fragment");
    if (shader == nullptr ||
        (g_strcmp0(shader, "off") != 0 &&
         g_strcmp0(shader, "grayscale") != 0 &&
         g_strcmp0(shader, "invert") != 0 &&
         g_strcmp0(shader, "custom") != 0)) {
      respond_error(call, "invalid_video_shader",
                    "Choose off, grayscale, invert, or custom.");
    } else if (g_strcmp0(shader, "custom") == 0 &&
               (fragment == nullptr || fragment[0] == '\0' ||
                std::strlen(fragment) > 262144)) {
      respond_error(call, "invalid_custom_video_shader",
                    "Custom GLSL source must be nonempty and at most 256 KiB.");
    } else if (plugin->pipeline != nullptr) {
      respond_error(call, "video_shader_in_use",
                    "Stop playback before changing the GLSL shader.");
    } else {
      plugin->gstreamer_video_shader = shader;
      plugin->gstreamer_video_shader_fragment =
          g_strcmp0(shader, "custom") == 0 ? fragment : "";
      plugin->gstreamer_video_shader_fragments.clear();
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setVideoOutputSink") == 0) {
    const gchar* sink = get_string_argument(arguments, "sink");
    if (sink == nullptr ||
        (g_strcmp0(sink, "flutterTexture") != 0 &&
         g_strcmp0(sink, "glimagesink") != 0 &&
         g_strcmp0(sink, "vulkansink") != 0)) {
      respond_error(call, "invalid_video_sink",
                    "Choose Flutter texture, glimagesink, or vulkansink.");
    } else if (plugin->pipeline != nullptr) {
      respond_error(call, "video_sink_in_use",
                    "Stop playback before changing the GStreamer video sink.");
    } else {
      plugin->gstreamer_video_sink = sink;
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setVideoOutputRect") == 0) {
    if (plugin->video_sink == nullptr ||
        !GST_IS_VIDEO_OVERLAY(plugin->video_sink)) {
      respond(call, fl_value_new_bool(false));
      return;
    }
    const double x = get_number_argument(arguments, "x", -1);
    const double y = get_number_argument(arguments, "y", -1);
    const double width = get_number_argument(arguments, "width", 0);
    const double height = get_number_argument(arguments, "height", 0);
    if (!std::isfinite(x) || !std::isfinite(y) ||
        !std::isfinite(width) || !std::isfinite(height) ||
        x < 0 || y < 0 || width <= 0 || height <= 0 ||
        x > G_MAXINT || y > G_MAXINT ||
        width > G_MAXINT || height > G_MAXINT) {
      respond_error(call, "invalid_video_rect",
                    "The GStreamer output rectangle is invalid.");
      return;
    }
    const gboolean updated = gst_video_overlay_set_render_rectangle(
        GST_VIDEO_OVERLAY(plugin->video_sink), static_cast<int>(x),
        static_cast<int>(y), static_cast<int>(width),
        static_cast<int>(height));
    respond(call, fl_value_new_bool(updated));
    return;
  }
  if (g_strcmp0(method, "captureVideoFrame") == 0) {
    capture_video_frame(plugin, call, arguments);
    return;
  }
  if (g_strcmp0(method, "copyVideoFrameToClipboard") == 0) {
    const gchar* image_path = get_string_argument(arguments, "path");
    std::string error;
    if (!copy_image_to_clipboard(image_path, &error)) {
      respond_error(call, "clipboard_copy_failed", error);
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "openBrowserWindow") == 0) {
    const gchar* uri = get_string_argument(arguments, "url");
    std::string error;
    if (!open_browser_window(uri, &error)) {
      respond_error(call, "browser_open_failed", error);
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setVideoProperties") == 0) {
    plugin->brightness = std::max(
        -100.0, std::min(100.0,
                         get_number_argument(arguments, "brightness", 0)));
    plugin->contrast = std::max(
        -100.0, std::min(100.0,
                         get_number_argument(arguments, "contrast", 0)));
    plugin->saturation = std::max(
        -100.0, std::min(100.0,
                         get_number_argument(arguments, "saturation", 0)));
    plugin->hue = std::max(
        -180.0, std::min(180.0, get_number_argument(arguments, "hue", 0)));
    apply_gstreamer_video_properties(plugin);
    apply_vlc_video_properties(plugin);
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "setVideoEffects") == 0) {
    const double gamma =
        get_number_argument(arguments, "gamma", std::nan(""));
    const double sigma = get_number_argument(
        arguments, "sigma", plugin->video_effect_sigma);
    if (!std::isfinite(gamma) || gamma < 0.1 || gamma > 4.0 ||
        !std::isfinite(sigma) || sigma < -20.0 || sigma > 20.0) {
      respond_error(call, "invalid_video_effect",
                    "Gamma must be between 0.1 and 4.0 and effect sigma "
                    "between -20 and 20.");
      return;
    }
    if (plugin->backend != Backend::kGStreamer) {
      respond_error(call, "unsupported_video_effect",
                    "These video effects are currently available on "
                    "GStreamer.");
      return;
    }
    plugin->video_gamma = gamma;
    plugin->video_effect_sigma = sigma;
    apply_gstreamer_video_gamma(plugin);
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "setVideoResize") == 0) {
    const gchar* condition = get_string_argument(arguments, "condition");
    FlValue* width_value =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "width");
    FlValue* height_value =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "height");
    static const std::array<const char*, 4> conditions = {
        "never", "smallerThanTarget", "largerThanTarget", "always"};
    const bool valid_condition =
        std::any_of(conditions.begin(), conditions.end(),
                    [condition](const char* candidate) {
                      return g_strcmp0(condition, candidate) == 0;
                    });
    if (!valid_condition || width_value == nullptr || height_value == nullptr ||
        fl_value_get_type(width_value) != FL_VALUE_TYPE_INT ||
        fl_value_get_type(height_value) != FL_VALUE_TYPE_INT) {
      respond_error(call, "invalid_video_resize",
                    "Choose a supported resize condition and target size.");
      return;
    }
    const int64_t width = fl_value_get_int(width_value);
    const int64_t height = fl_value_get_int(height_value);
    if (width < 16 || width > 8192 || height < 16 || height > 8192) {
      respond_error(call, "invalid_video_resize",
                    "Video resize dimensions must be between 16 and 8192.");
      return;
    }
    if (plugin->backend != Backend::kGStreamer &&
        plugin->backend != Backend::kVlc) {
      respond_error(call, "unsupported_video_resize",
                    "Native video resizing requires GStreamer or VLC.");
      return;
    }
    {
      std::lock_guard<std::mutex> lock(plugin->video_resize_mutex);
      plugin->video_resize_condition = condition;
      plugin->video_resize_width = static_cast<int>(width);
      plugin->video_resize_height = static_cast<int>(height);
    }
    if (plugin->backend == Backend::kGStreamer) {
      GstPad* scale_sink = nullptr;
      {
        std::lock_guard<std::mutex> lock(plugin->video_resize_mutex);
        if (plugin->video_scale != nullptr) {
          scale_sink = gst_element_get_static_pad(plugin->video_scale, "sink");
        }
      }
      if (scale_sink != nullptr) {
        GstCaps* current_caps = gst_pad_get_current_caps(scale_sink);
        apply_gstreamer_video_resize_caps(plugin, current_caps);
        if (current_caps != nullptr) gst_caps_unref(current_caps);
        gst_object_unref(scale_sink);
      }
    }
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "setVideoTransform") == 0) {
    const gchar* transform = get_string_argument(arguments, "transform");
    const gchar* crop_aspect = get_string_argument(arguments, "cropAspect");
    FlValue* deinterlace_value =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "deinterlace");
    const auto read_crop_margin = [arguments](const gchar* key, int* margin) {
      FlValue* value =
          arguments == nullptr ? nullptr : fl_value_lookup_string(arguments, key);
      if (value == nullptr || fl_value_get_type(value) != FL_VALUE_TYPE_INT) {
        return false;
      }
      const int64_t candidate = fl_value_get_int(value);
      if (candidate < 0 || candidate > 4096) {
        return false;
      }
      *margin = static_cast<int>(candidate);
      return true;
    };
    int crop_left = 0;
    int crop_right = 0;
    int crop_top = 0;
    int crop_bottom = 0;
    int bottom_margin_percent = -1;
    FlValue* bottom_margin_value =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "bottomMarginPercent");
    if (bottom_margin_value != nullptr &&
        fl_value_get_type(bottom_margin_value) == FL_VALUE_TYPE_INT) {
      bottom_margin_percent =
          static_cast<int>(fl_value_get_int(bottom_margin_value));
    }
    const bool valid_crop_margins =
        read_crop_margin("cropLeft", &crop_left) &&
        read_crop_margin("cropRight", &crop_right) &&
        read_crop_margin("cropTop", &crop_top) &&
        read_crop_margin("cropBottom", &crop_bottom);
    const bool valid_bottom_margin_percent =
        bottom_margin_percent >= 0 && bottom_margin_percent <= 30 &&
        bottom_margin_percent % 5 == 0;
    static const std::array<const char*, 8> transforms = {
        "identity", "rotate90", "rotate180", "rotate270",
        "flipHorizontal", "flipVertical", "transpose", "transverse"};
    int direction = -1;
    for (size_t index = 0; index < transforms.size(); ++index) {
      if (g_strcmp0(transform, transforms[index]) == 0) {
        direction = static_cast<int>(index);
        break;
      }
    }
    const bool valid_crop_aspect =
        g_strcmp0(crop_aspect, "original") == 0 ||
        g_strcmp0(crop_aspect, "ratio4x3") == 0 ||
        g_strcmp0(crop_aspect, "ratio16x9") == 0 ||
        g_strcmp0(crop_aspect, "ratio21x9") == 0 ||
        g_strcmp0(crop_aspect, "ratio16x10") == 0 ||
        g_strcmp0(crop_aspect, "ratio185x100") == 0 ||
        g_strcmp0(crop_aspect, "ratio235x100") == 0 ||
        g_strcmp0(crop_aspect, "square") == 0;
    if (direction < 0 || !valid_crop_aspect || !valid_crop_margins ||
        !valid_bottom_margin_percent ||
        deinterlace_value == nullptr ||
        fl_value_get_type(deinterlace_value) != FL_VALUE_TYPE_BOOL) {
      respond_error(call, "invalid_video_transform",
                    "Choose supported video geometry and deinterlace options.");
      return;
    }
    if (plugin->backend != Backend::kGStreamer) {
      respond_error(call, "unsupported_video_transform",
                    "Video transforms are currently available on GStreamer.");
      return;
    }
    plugin->video_direction = direction;
    plugin->video_deinterlace_enabled =
        fl_value_get_bool(deinterlace_value);
    plugin->crop_aspect = crop_aspect;
    {
      std::lock_guard<std::mutex> lock(plugin->stereo_mutex);
      plugin->crop_left = crop_left;
      plugin->crop_right = crop_right;
      plugin->crop_top = crop_top;
      plugin->crop_bottom = crop_bottom;
      plugin->crop_bottom_percent = bottom_margin_percent;
    }
    apply_gstreamer_video_geometry(plugin);
    apply_gstreamer_stereo_crop(plugin);
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "setVideoStereoMode") == 0) {
    const gchar* layout = get_string_argument(arguments, "layout");
    const gchar* eye = get_string_argument(arguments, "eye");
    const bool valid_layout =
        g_strcmp0(layout, "disabled") == 0 ||
        g_strcmp0(layout, "sideBySide") == 0 ||
        g_strcmp0(layout, "topBottom") == 0;
    const bool valid_eye = g_strcmp0(eye, "left") == 0 ||
                           g_strcmp0(eye, "right") == 0;
    if (!valid_layout || !valid_eye) {
      respond_error(call, "invalid_stereo_mode",
                    "Choose a supported stereo source layout and eye.");
      return;
    }
    if (plugin->backend != Backend::kGStreamer) {
      respond_error(call, "unsupported_stereo_mode",
                    "SBS/TAB to 2D conversion is currently available on "
                    "GStreamer.");
      return;
    }
    {
      std::lock_guard<std::mutex> lock(plugin->stereo_mutex);
      plugin->stereo_layout = layout;
      plugin->stereo_eye = eye;
    }
    apply_gstreamer_stereo_crop(plugin);
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "getState") == 0) {
    respond(call, get_player_state(plugin));
    return;
  }
  if (g_strcmp0(method, "listAudioCaptureDevices") == 0) {
    std::string error;
    FlValue* devices = list_audio_capture_devices(&error);
    if (devices == nullptr) {
      respond_error(call, "audio_devices_unavailable", error);
    } else {
      respond(call, devices);
    }
    return;
  }
  if (g_strcmp0(method, "listAudioOutputDevices") == 0) {
    const gchar* backend = get_string_argument(arguments, "backend");
    std::string error;
    FlValue* devices = nullptr;
    if (g_strcmp0(backend, "gstreamer") == 0) {
      devices = list_audio_output_devices(&error);
    } else if (g_strcmp0(backend, "vlc") == 0) {
      devices = list_vlc_audio_output_devices(plugin, &error);
    } else {
      error = "Choose GStreamer or VLC to enumerate native output devices.";
    }
    if (devices == nullptr) {
      respond_error(call, "audio_output_devices_unavailable", error);
    } else {
      respond(call, devices);
    }
    return;
  }
  if (g_strcmp0(method, "setAudioEqualizer") == 0) {
    FlValue* enabled_value = fl_value_lookup_string(arguments, "enabled");
    FlValue* gains_value = fl_value_lookup_string(arguments, "gains");
    if (enabled_value == nullptr ||
        fl_value_get_type(enabled_value) != FL_VALUE_TYPE_BOOL ||
        gains_value == nullptr ||
        fl_value_get_type(gains_value) != FL_VALUE_TYPE_LIST ||
        fl_value_get_length(gains_value) != kAudioEqualizerFrequencies.size()) {
      respond_error(call, "invalid_audio_equalizer",
                    "The audio equalizer requires an enabled flag and ten bands.");
      return;
    }

    std::vector<double> gains;
    gains.reserve(kAudioEqualizerFrequencies.size());
    for (size_t index = 0; index < kAudioEqualizerFrequencies.size(); ++index) {
      FlValue* gain_value = fl_value_get_list_value(gains_value, index);
      double gain = 0;
      if (gain_value == nullptr ||
          (fl_value_get_type(gain_value) != FL_VALUE_TYPE_INT &&
           fl_value_get_type(gain_value) != FL_VALUE_TYPE_FLOAT)) {
        respond_error(call, "invalid_audio_equalizer",
                      "Each audio equalizer band must be a number.");
        return;
      }
      gain = fl_value_get_type(gain_value) == FL_VALUE_TYPE_INT
                 ? static_cast<double>(fl_value_get_int(gain_value))
                 : fl_value_get_float(gain_value);
      if (!std::isfinite(gain) || gain < -20 || gain > 20) {
        respond_error(call, "invalid_audio_equalizer",
                      "Audio equalizer bands must be from -20 to 20 dB.");
        return;
      }
      gains.push_back(gain);
    }

    const bool enabled = fl_value_get_bool(enabled_value);
    const auto previous_enabled = plugin->audio_equalizer_enabled;
    const auto previous_gains = plugin->audio_equalizer_gains;
    plugin->audio_equalizer_enabled = enabled;
    plugin->audio_equalizer_gains = std::move(gains);
    std::string error;
    bool success = true;
    if (plugin->backend == Backend::kGStreamer &&
        plugin->pipeline != nullptr && !plugin->live_screen_capture &&
        !plugin->live_v4l2_audio_capture) {
      success = configure_gstreamer_audio_equalizer(
          plugin, plugin->pipeline, &error);
    } else if (plugin->backend == Backend::kGStreamer &&
               plugin->live_v4l2_audio_capture) {
      if (plugin->audio_equalizer == nullptr && enabled) {
        success = false;
        error = "Stop and reopen live V4L2 capture before enabling its audio equalizer.";
      } else if (plugin->audio_equalizer != nullptr) {
        const auto applied_gains =
            enabled ? plugin->audio_equalizer_gains
                    : std::vector<double>(kAudioEqualizerFrequencies.size(),
                                          0.0);
        success = set_gstreamer_audio_equalizer_bands(
            plugin->audio_equalizer, applied_gains, &error);
      }
    } else if (plugin->backend == Backend::kVlc) {
      success = apply_vlc_audio_equalizer(plugin, &error);
    }
    if (!success) {
      if (plugin->live_v4l2_audio_capture &&
          plugin->audio_equalizer != nullptr) {
        std::string restore_error;
        const auto restore_gains =
            previous_enabled
                ? previous_gains
                : std::vector<double>(kAudioEqualizerFrequencies.size(), 0.0);
        if (!set_gstreamer_audio_equalizer_bands(
                plugin->audio_equalizer, restore_gains, &restore_error)) {
          error += " Also failed to restore the previous equalizer state: " +
                   restore_error;
        }
      }
      plugin->audio_equalizer_enabled = previous_enabled;
      plugin->audio_equalizer_gains = previous_gains;
      respond_error(call, "audio_equalizer_unavailable", error);
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setAudioOutputDevice") == 0) {
    const gchar* backend = get_string_argument(arguments, "backend");
    const gchar* device_id = get_string_argument(arguments, "deviceId");
    if (device_id == nullptr || std::strlen(device_id) > 4096) {
      respond_error(call, "invalid_audio_output_device",
                    "A valid audio output device ID is required.");
      return;
    }
    if (g_strcmp0(backend, "gstreamer") == 0) {
      plugin->gstreamer_audio_output_device = device_id;
    } else if (g_strcmp0(backend, "vlc") == 0) {
      plugin->vlc_audio_output_device = device_id;
    } else {
      respond_error(call, "unsupported_audio_output_backend",
                    "Native output selection requires GStreamer or VLC.");
      return;
    }
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "findBluRayMainPlaylist") == 0) {
    const gchar* device_path = get_string_argument(arguments, "devicePath");
    const double minimum_title_length_seconds =
        get_number_argument(arguments, "minimumTitleLengthSeconds", -1);
    if (device_path == nullptr || !g_path_is_absolute(device_path) ||
        !std::isfinite(minimum_title_length_seconds) ||
        std::floor(minimum_title_length_seconds) !=
            minimum_title_length_seconds ||
        minimum_title_length_seconds < 0 ||
        minimum_title_length_seconds > 3600) {
      respond_error(call, "invalid_argument",
                    "A valid Blu-ray path and minimum title duration are required.");
      return;
    }

    auto* request = new BluRayPlaylistRequest{
        FL_METHOD_CALL(g_object_ref(call)), device_path,
        static_cast<uint32_t>(minimum_title_length_seconds)};
    GTask* task = g_task_new(nullptr, nullptr,
                             on_bluray_playlist_query_completed, nullptr);
    g_task_set_task_data(task, request, destroy_bluray_playlist_request);
    g_task_run_in_thread(task, find_bluray_playlist_in_background);
    g_object_unref(task);
    return;
  }
  if (g_strcmp0(method, "listBluRayPlaylists") == 0) {
    const gchar* device_path = get_string_argument(arguments, "devicePath");
    const double minimum_title_length_seconds =
        get_number_argument(arguments, "minimumTitleLengthSeconds", -1);
    if (device_path == nullptr || !g_path_is_absolute(device_path) ||
        !std::isfinite(minimum_title_length_seconds) ||
        std::floor(minimum_title_length_seconds) !=
            minimum_title_length_seconds ||
        minimum_title_length_seconds < 0 ||
        minimum_title_length_seconds > 3600) {
      respond_error(call, "invalid_argument",
                    "A valid Blu-ray path and minimum title duration are required.");
      return;
    }

    auto* request = new BluRayPlaylistListRequest{
        FL_METHOD_CALL(g_object_ref(call)), device_path,
        static_cast<uint32_t>(minimum_title_length_seconds), {}};
    GTask* task = g_task_new(nullptr, nullptr,
                             on_bluray_playlist_list_completed, nullptr);
    g_task_set_task_data(task, request, destroy_bluray_playlist_list_request);
    g_task_run_in_thread(task, list_bluray_playlists_in_background);
    g_object_unref(task);
    return;
  }
  if (g_strcmp0(method, "setDvbChannelsFile") == 0) {
    const gchar* path = get_string_argument(arguments, "path");
    if (path == nullptr || *path == '\0') {
      respond_error(call, "invalid_argument",
                    "A DVB channel configuration file is required.");
    } else if (!g_setenv("GST_DVB_CHANNELS_CONF", path, TRUE)) {
      respond_error(call, "environment_error",
                    "Could not configure the GStreamer DVB channel file.");
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setNextMedia") == 0) {
    const gchar* location = get_string_argument(arguments, "location");
    std::string error;
    gchar* uri = nullptr;
    if (location == nullptr || *location == '\0') {
      if (plugin->backend == Backend::kGStreamer) {
        std::lock_guard<std::mutex> lock(plugin->transition_mutex);
        plugin->pending_next_uri.clear();
      } else if (plugin->backend == Backend::kVlc) {
        clear_vlc_next_media(plugin);
      }
      respond(call, fl_value_new_bool(true));
    } else if (plugin->backend == Backend::kVlc) {
      if (plugin->vlc_media_list == nullptr ||
          plugin->vlc_list_player == nullptr) {
        respond(call, fl_value_new_bool(false));
        return;
      }
      libvlc_media_t* media = create_vlc_media(plugin, location, &error);
      if (media == nullptr) {
        respond_error(call, "invalid_media", error);
        return;
      }
      char* media_mrl = libvlc_media_get_mrl(media);
      const std::string pending_mrl =
          media_mrl == nullptr ? "" : media_mrl;
      if (media_mrl != nullptr) libvlc_free(media_mrl);
      clear_vlc_next_media(plugin);
      int add_result = -1;
      {
        std::lock_guard<std::mutex> lock(plugin->vlc_transition_mutex);
        libvlc_media_list_lock(plugin->vlc_media_list);
        add_result =
            libvlc_media_list_add_media(plugin->vlc_media_list, media);
        if (add_result == 0) {
          plugin->vlc_pending_media_index =
              libvlc_media_list_count(plugin->vlc_media_list) - 1;
          libvlc_media_retain(media);
          plugin->vlc_pending_media = media;
          plugin->vlc_pending_mrl = pending_mrl;
          plugin->vlc_transition_pending = true;
          plugin->vlc_transition_failed = false;
        }
        libvlc_media_list_unlock(plugin->vlc_media_list);
      }
      libvlc_media_release(media);
      if (add_result != 0) {
        respond_error(call, "queue_failed",
                      "libVLC could not queue the next media item.");
      } else {
        respond(call, fl_value_new_bool(true));
      }
    } else if (plugin->backend != Backend::kGStreamer) {
      respond(call, fl_value_new_bool(false));
    } else if (!parse_media_uri(location, &uri, &error)) {
      respond_error(call, "invalid_media", error);
    } else {
      std::lock_guard<std::mutex> lock(plugin->transition_mutex);
      plugin->pending_next_uri = uri;
      plugin->transition_armed = false;
      g_free(uri);
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "skipChapter") == 0) {
    const gchar* direction = get_string_argument(arguments, "direction");
    if (g_strcmp0(direction, "next") != 0 &&
        g_strcmp0(direction, "previous") != 0) {
      respond_error(call, "invalid_argument",
                    "Chapter direction must be next or previous.");
      return;
    }
    const bool forward = g_strcmp0(direction, "next") == 0;
    const bool success =
        plugin->backend == Backend::kGStreamer
            ? skip_gstreamer_chapter(plugin, forward)
            : plugin->backend == Backend::kVlc
                  ? skip_vlc_chapter(plugin, forward)
                  : false;
    respond(call, fl_value_new_bool(success));
    return;
  }
  if (g_strcmp0(method, "setSubtitleTrack") == 0) {
    const double track_id_value = get_number_argument(arguments, "trackId", -2);
    if (!std::isfinite(track_id_value) ||
        std::floor(track_id_value) != track_id_value ||
        track_id_value < -1 ||
        track_id_value > static_cast<double>(G_MAXINT)) {
      respond_error(call, "invalid_argument",
                    "Subtitle track ID must be an integer of -1 or greater.");
      return;
    }
    const int track_id = static_cast<int>(track_id_value);
    bool success = false;
    if (plugin->backend == Backend::kGStreamer &&
        (plugin->live_screen_capture || plugin->live_v4l2_audio_capture)) {
      success = track_id == -1;
    } else if (plugin->backend == Backend::kGStreamer &&
               plugin->pipeline != nullptr) {
      gint track_count = 0;
      g_object_get(plugin->pipeline, "n-text", &track_count, nullptr);
      if (track_id < track_count) {
        g_object_set(plugin->pipeline, "current-text", track_id, nullptr);
        success = true;
      }
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_player != nullptr) {
      success = libvlc_video_set_spu(plugin->vlc_player, track_id) == 0;
    }
    if (!success) {
      respond_error(call, "subtitle_track_failed",
                    "The selected subtitle track is unavailable.");
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "loadExternalSubtitle") == 0) {
    const gchar* path = get_string_argument(arguments, "path");
    if (path == nullptr || *path == '\0' ||
        !g_path_is_absolute(path) ||
        !g_file_test(path, G_FILE_TEST_IS_REGULAR)) {
      respond_error(call, "invalid_argument",
                    "Choose an existing absolute subtitle file path.");
      return;
    }
    GError* error = nullptr;
    gchar* uri = g_filename_to_uri(path, nullptr, &error);
    if (uri == nullptr) {
      respond_error(call, "subtitle_load_failed",
                    error == nullptr ? "Could not convert subtitle path to URI."
                                     : error->message);
      g_clear_error(&error);
      return;
    }
    bool success = false;
    if (plugin->backend == Backend::kGStreamer &&
        plugin->pipeline != nullptr && !plugin->live_screen_capture &&
        !plugin->live_v4l2_audio_capture) {
      GParamSpec* property = g_object_class_find_property(
          G_OBJECT_GET_CLASS(plugin->pipeline), "suburi");
      if (property != nullptr &&
          (property->flags & G_PARAM_WRITABLE) != 0) {
        g_object_set(plugin->pipeline, "suburi", uri, nullptr);
        success = true;
      }
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_player != nullptr) {
      success = libvlc_media_player_add_slave(
                    plugin->vlc_player, libvlc_media_slave_type_subtitle, uri,
                    true) == 0;
    }
    g_free(uri);
    if (!success) {
      respond_error(call, "subtitle_load_failed",
                    "The current native backend could not load the subtitle.");
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setSubtitleDelay") == 0) {
    FlValue* delay_value =
        arguments == nullptr
            ? nullptr
            : fl_value_lookup_string(arguments, "delaySeconds");
    if (delay_value == nullptr ||
        (fl_value_get_type(delay_value) != FL_VALUE_TYPE_INT &&
         fl_value_get_type(delay_value) != FL_VALUE_TYPE_FLOAT)) {
      respond_error(call, "invalid_argument",
                    "Subtitle delay must be a numeric value.");
      return;
    }
    const double delay_seconds =
        get_number_argument(arguments, "delaySeconds", 0);
    if (!std::isfinite(delay_seconds) || std::abs(delay_seconds) > 3600) {
      respond_error(call, "invalid_argument",
                    "Subtitle delay must be between -3600 and 3600 seconds.");
      return;
    }
    bool success = false;
    if (plugin->backend == Backend::kGStreamer &&
        plugin->pipeline != nullptr && !plugin->live_screen_capture &&
        !plugin->live_v4l2_audio_capture) {
      const auto delay = static_cast<gint64>(std::llround(
          delay_seconds * static_cast<double>(GST_SECOND)));
      g_object_set(plugin->pipeline, "subtitle-offset", delay, nullptr);
      success = true;
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_player != nullptr) {
      const auto delay = static_cast<int64_t>(
          std::llround(delay_seconds * 1000000.0));
      success =
          libvlc_video_set_spu_delay(plugin->vlc_player, delay) == 0;
    }
    if (!success) {
      respond_error(call, "subtitle_delay_failed",
                    "The current backend could not change subtitle delay.");
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setBackend") == 0) {
    const gchar* backend = get_string_argument(arguments, "backend");
    const gchar* audio_output_device =
        get_string_argument(arguments, "audioOutputDevice");
    if (g_strcmp0(backend, "mpv") == 0) {
      stop_native_player(plugin);
      plugin->backend = Backend::kMpv;
      respond(call, fl_value_new_bool(true));
    } else if (g_strcmp0(backend, "gstreamer") == 0 ||
               g_strcmp0(backend, "vlc") == 0) {
      stop_native_player(plugin);
      if (g_strcmp0(backend, "vlc") == 0) {
        plugin->backend = Backend::kVlc;
        plugin->vlc_audio_output_device =
            audio_output_device == nullptr ? "" : audio_output_device;
      } else {
        plugin->backend = Backend::kGStreamer;
        plugin->gstreamer_audio_output_device =
            audio_output_device == nullptr ? "" : audio_output_device;
      }
      plugin->error.clear();
      respond(call, fl_value_new_bool(true));
    } else {
      respond_error(call, "invalid_backend", "Unknown playback backend.");
    }
    return;
  }
  if (g_strcmp0(method, "startV4l2Timeshift") == 0) {
    const gchar* device_path = get_string_argument(arguments, "devicePath");
    const gchar* audio_device_id =
        get_string_argument(arguments, "audioCaptureDevice");
    const std::string path = device_path == nullptr ? "" : device_path;
    const std::string prefix = "/dev/video";
    const bool valid_path =
        path.compare(0, prefix.size(), prefix) == 0 &&
        path.size() > prefix.size() &&
        std::all_of(path.begin() + prefix.size(), path.end(),
                    [](char value) { return value >= '0' && value <= '9'; });
    if (!valid_path) {
      respond_error(call, "invalid_argument",
                    "A valid V4L2 device path is required.");
      return;
    }
    stop_v4l2_timeshift(plugin);
    std::string playback_uri;
    std::string error;
    if (!create_v4l2_timeshift_pipeline(
            plugin, path, audio_device_id == nullptr ? "" : audio_device_id,
            &playback_uri, &error)) {
      respond_error(call, "timeshift_start_failed", error);
    } else {
      respond(call, fl_value_new_string(playback_uri.c_str()));
    }
    return;
  }
  if (g_strcmp0(method, "stopV4l2Timeshift") == 0) {
    stop_v4l2_timeshift(plugin);
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "getV4l2TimeshiftError") == 0) {
    respond(call, fl_value_new_string(plugin->v4l2_timeshift_error.c_str()));
    return;
  }
  if (g_strcmp0(method, "open") == 0) {
    const gchar* location = get_string_argument(arguments, "location");
    const gchar* source_device = get_string_argument(arguments, "sourceDevice");
    const gchar* audio_capture_device =
        get_string_argument(arguments, "audioCaptureDevice");
    if (g_strcmp0(source_device, kLiveScreenCaptureSourceDevice) == 0) {
      const double frame_rate =
          get_number_argument(arguments, "captureFrameRate", 30);
      const double smoothing_sigma =
          get_number_argument(arguments, "captureSmoothingSigma", 0.0);
      FlValue* include_cursor_value =
          fl_value_lookup_string(arguments, "captureIncludeCursor");
      const bool include_cursor = include_cursor_value == nullptr ||
                                  get_bool_argument(arguments,
                                                    "captureIncludeCursor");
      const bool split = get_bool_argument(arguments, "captureSplit");
      LivePipCaptureOptions pip;
      pip.enabled = get_bool_argument(arguments, "capturePip");
      const bool supported_frame_rate =
          frame_rate == 1 || frame_rate == 5 || frame_rate == 10 ||
          frame_rate == 15 || frame_rate == 20 || frame_rate == 24 ||
          frame_rate == 25 || frame_rate == 29 || frame_rate == 30 ||
          frame_rate == 35 || frame_rate == 40 || frame_rate == 45 ||
          frame_rate == 50 || frame_rate == 55 || frame_rate == 60;
      if (!std::isfinite(frame_rate) || std::floor(frame_rate) != frame_rate ||
          !supported_frame_rate || !std::isfinite(smoothing_sigma) ||
          smoothing_sigma < 0 || smoothing_sigma > 5) {
        respond_error(call, "invalid_screen_capture_settings",
                      "Live screen capture frame rate must be one of the "
                      "supported 1 to 60 FPS rates and "
                      "smoothing sigma must be 0 to 5.");
        return;
      }
      if (pip.enabled) {
        const double area_values[] = {
            get_number_argument(arguments, "captureArea1X", -1),
            get_number_argument(arguments, "captureArea1Y", -1),
            get_number_argument(arguments, "captureArea1Width", -1),
            get_number_argument(arguments, "captureArea1Height", -1),
            get_number_argument(arguments, "captureArea2X", -1),
            get_number_argument(arguments, "captureArea2Y", -1),
            get_number_argument(arguments, "captureArea2Width", -1),
            get_number_argument(arguments, "captureArea2Height", -1),
            get_number_argument(arguments, "capturePipPrimaryArea", -1),
            get_number_argument(arguments, "capturePipSizePercent", -1),
            get_number_argument(arguments, "capturePipHorizontalPosition", -1),
            get_number_argument(arguments, "capturePipVerticalPosition", -1),
        };
        bool valid_values = true;
        for (double value : area_values) {
          valid_values = valid_values && std::isfinite(value) &&
                         std::floor(value) == value && value >= 0 &&
                         value <= 100000;
        }
        valid_values = valid_values && area_values[2] > 0 &&
                       area_values[3] > 0 && area_values[6] > 0 &&
                       area_values[7] > 0 &&
                       (area_values[8] == 1 || area_values[8] == 2) &&
                       area_values[9] >= 10 && area_values[9] <= 90 &&
                       area_values[10] <= 100 && area_values[11] <= 100;
        if (!valid_values) {
          respond_error(
              call, "invalid_live_pip_capture_settings",
              "Live PIP requires two valid saved areas, a primary area of 1 "
              "or 2, size from 10 to 90 percent, and positions from 0 to "
              "100 percent.");
          return;
        }
        pip.area1_x = static_cast<int>(area_values[0]);
        pip.area1_y = static_cast<int>(area_values[1]);
        pip.area1_width = static_cast<int>(area_values[2]);
        pip.area1_height = static_cast<int>(area_values[3]);
        pip.area2_x = static_cast<int>(area_values[4]);
        pip.area2_y = static_cast<int>(area_values[5]);
        pip.area2_width = static_cast<int>(area_values[6]);
        pip.area2_height = static_cast<int>(area_values[7]);
        pip.primary_area = static_cast<int>(area_values[8]);
        pip.size_percent = static_cast<int>(area_values[9]);
        pip.horizontal_position = static_cast<int>(area_values[10]);
        pip.vertical_position = static_cast<int>(area_values[11]);
      }
      start_live_screen_capture(call, plugin, static_cast<int>(frame_rate),
                                smoothing_sigma, include_cursor, split, pip);
      return;
    }
    if (plugin->active_portal_capture_request != nullptr) {
      finish_portal_capture_request(plugin->active_portal_capture_request,
                                    "Live screen capture was interrupted.",
                                    true);
    }
    if (plugin->live_screen_capture || plugin->live_v4l2_audio_capture) {
      destroy_gstreamer_pipeline(plugin);
    }
    plugin->source_device = source_device == nullptr ? "" : source_device;
    plugin->audio_capture_device =
        audio_capture_device == nullptr ? "" : audio_capture_device;
    std::string error;
    bool success = false;
    if (plugin->backend == Backend::kGStreamer) {
      if (!plugin->audio_capture_device.empty()) {
        if (plugin->source_device.empty()) {
          error = "A V4L2 video device is required for audio capture.";
        } else {
          success = create_live_v4l2_audio_capture_pipeline(
              plugin, plugin->audio_capture_device, &error);
        }
      } else {
        success = open_gstreamer_media(plugin, location, &error) !=
                  GST_STATE_CHANGE_FAILURE;
      }
    } else if (plugin->backend == Backend::kVlc) {
      if (!plugin->audio_capture_device.empty()) {
        error = "Synchronized V4L2 audio capture requires the GStreamer "
                "backend.";
      } else {
        success = open_vlc_media(plugin, location, &error);
      }
    } else {
      error = plugin->audio_capture_device.empty()
                  ? "The mpv backend is managed by media_kit."
                  : "Synchronized V4L2 audio capture requires the GStreamer "
                    "backend.";
    }
    if (success) {
      respond(call, fl_value_new_bool(true));
    } else {
      plugin->error = error;
      respond_error(call, "open_failed", error);
    }
    return;
  }
  if (g_strcmp0(method, "play") == 0) {
    bool success = false;
    if (plugin->backend == Backend::kGStreamer &&
        plugin->pipeline != nullptr) {
      success = gst_element_set_state(plugin->pipeline, GST_STATE_PLAYING) !=
                GST_STATE_CHANGE_FAILURE;
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_list_player != nullptr) {
      if (!plugin->vlc_list_player_started) {
        success =
            libvlc_media_list_player_play_item_at_index(
                plugin->vlc_list_player, 0) == 0;
        if (success) {
          plugin->vlc_list_player_started = true;
          schedule_vlc_pending_seek(plugin);
        }
      } else {
        libvlc_media_list_player_play(plugin->vlc_list_player);
        success = true;
      }
    }
    if (!success) {
      respond_error(call, "play_failed", "No native media is ready to play.");
    } else {
      plugin->completed = false;
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "pause") == 0) {
    if (plugin->backend == Backend::kGStreamer &&
        plugin->pipeline != nullptr) {
      gst_element_set_state(plugin->pipeline, GST_STATE_PAUSED);
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_list_player != nullptr) {
      libvlc_media_list_player_set_pause(plugin->vlc_list_player, 1);
    }
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "stop") == 0) {
    stop_native_player(plugin);
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "seek") == 0) {
    const double seconds = std::max(
        0.0, get_number_argument(arguments, "seconds", 0.0));
    bool success = false;
    if (plugin->backend == Backend::kGStreamer &&
        plugin->pipeline != nullptr) {
      success = gst_element_seek_simple(
          plugin->pipeline, GST_FORMAT_TIME,
          static_cast<GstSeekFlags>(GST_SEEK_FLAG_FLUSH |
                                    GST_SEEK_FLAG_ACCURATE),
          static_cast<gint64>(seconds * GST_SECOND));
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_player != nullptr) {
      const auto state = libvlc_media_player_get_state(plugin->vlc_player);
      plugin->vlc_pending_seek_ms =
          static_cast<libvlc_time_t>(seconds * 1000);
      if (state == libvlc_Playing || state == libvlc_Paused) {
        libvlc_media_player_set_time(plugin->vlc_player,
                                     plugin->vlc_pending_seek_ms);
        plugin->vlc_pending_seek_ms = -1;
      } else {
        schedule_vlc_pending_seek(plugin);
      }
      success = true;
    }
    if (!success) {
      respond_error(call, "seek_failed", "The current media cannot be seeked.");
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "setVolume") == 0) {
    const double volume = std::max(
        0.0, std::min(2.0, get_number_argument(arguments, "volume", 1.0)));
    if (plugin->backend == Backend::kGStreamer &&
        plugin->live_v4l2_audio_capture &&
        plugin->audio_volume != nullptr) {
      g_object_set(plugin->audio_volume, "volume", volume, nullptr);
    } else if (plugin->backend == Backend::kGStreamer &&
               plugin->pipeline != nullptr &&
               !plugin->live_screen_capture) {
      g_object_set(plugin->pipeline, "volume", volume, nullptr);
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_player != nullptr) {
      libvlc_audio_set_volume(plugin->vlc_player,
                              static_cast<int>(std::lround(volume * 100)));
    }
    respond(call, fl_value_new_bool(true));
    return;
  }
  if (g_strcmp0(method, "setRate") == 0) {
    const double rate = std::max(
        0.25, std::min(4.0, get_number_argument(arguments, "rate", 1.0)));
    bool success = false;
    if (plugin->backend == Backend::kGStreamer &&
        plugin->pipeline != nullptr) {
      gint64 position = 0;
      gst_element_query_position(plugin->pipeline, GST_FORMAT_TIME, &position);
      success = gst_element_seek(
          plugin->pipeline, rate, GST_FORMAT_TIME,
          static_cast<GstSeekFlags>(GST_SEEK_FLAG_FLUSH |
                                    GST_SEEK_FLAG_ACCURATE),
          GST_SEEK_TYPE_SET, position, GST_SEEK_TYPE_NONE, GST_CLOCK_TIME_NONE);
    } else if (plugin->backend == Backend::kVlc &&
               plugin->vlc_player != nullptr) {
      success = libvlc_media_player_set_rate(
                    plugin->vlc_player, static_cast<float>(rate)) == 0;
    }
    if (!success) {
      respond_error(call, "rate_failed",
                    "The current backend could not change playback speed.");
    } else {
      respond(call, fl_value_new_bool(true));
    }
    return;
  }
  if (g_strcmp0(method, "dispose") == 0) {
    stop_native_player(plugin);
    respond(call, fl_value_new_bool(true));
    return;
  }

  g_autoptr(FlMethodResponse) response =
      FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  fl_method_call_respond(call, response, nullptr);
}

}  // namespace

namespace {

gboolean on_native_drag_motion(GtkWidget* widget,
                               GdkDragContext* context,
                               gint /*x*/,
                               gint /*y*/,
                               guint time,
                               gpointer /*user_data*/) {
  gdk_drag_status(context, GDK_ACTION_COPY, time);
  gtk_drag_unhighlight(widget);
  return TRUE;
}

void on_native_drag_leave(GtkWidget* widget,
                          GdkDragContext* /*context*/,
                          guint /*time*/,
                          gpointer /*user_data*/) {
  gtk_drag_unhighlight(widget);
}

void on_native_drag_data_received(GtkWidget* /*widget*/,
                                  GdkDragContext* context,
                                  gint /*x*/,
                                  gint /*y*/,
                                  GtkSelectionData* data,
                                  guint /*info*/,
                                  guint time,
                                  gpointer user_data) {
  auto* plugin = static_cast<Plugin*>(user_data);
  g_autoptr(FlValue) paths = fl_value_new_list();
  gchar** uris = gtk_selection_data_get_uris(data);
  if (uris != nullptr) {
    for (gchar** uri = uris; *uri != nullptr; ++uri) {
      g_autofree gchar* path =
          g_filename_from_uri(*uri, nullptr, nullptr);
      if (path != nullptr) {
        fl_value_append_take(
            paths,
            fl_value_new_string(path));
      }
    }
    g_strfreev(uris);
  }
  fl_method_channel_invoke_method(
      plugin->channel,
      "onNativeDragDone",
      paths,
      nullptr,
      nullptr,
      nullptr);
  gtk_drag_finish(context, TRUE, FALSE, time);
}

}  // namespace

void rein_player_backend_plugin_register_with_registrar(
    FlPluginRegistrar* registrar) {
  auto* plugin = new Plugin();
  plugin->view = fl_plugin_registrar_get_view(registrar);
  plugin->texture_registrar = FL_TEXTURE_REGISTRAR(
      g_object_ref(fl_plugin_registrar_get_texture_registrar(registrar)));
  plugin->texture = backend_texture_new();
  if (!fl_texture_registrar_register_texture(
          plugin->texture_registrar, FL_TEXTURE(plugin->texture))) {
    g_warning("Could not register the native playback texture.");
  }

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  plugin->channel = fl_method_channel_new(
      fl_plugin_registrar_get_messenger(registrar), kChannelName,
      FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(plugin->channel, on_method_call,
                                            plugin, nullptr);
  GtkWidget* top_level =
      gtk_widget_get_toplevel(GTK_WIDGET(plugin->view));
  if (GTK_IS_WINDOW(top_level)) {
    static GtkTargetEntry drag_targets[] = {
        {g_strdup("text/uri-list"), 0, 0},
    };
    gtk_drag_dest_set(top_level,
                      GTK_DEST_DEFAULT_ALL,
                      drag_targets,
                      1,
                      GDK_ACTION_COPY);
    g_signal_connect(top_level,
                     "drag-motion",
                     G_CALLBACK(on_native_drag_motion),
                     plugin);
    g_signal_connect(top_level,
                     "drag-leave",
                     G_CALLBACK(on_native_drag_leave),
                     plugin);
    g_signal_connect(top_level,
                     "drag-data-received",
                     G_CALLBACK(on_native_drag_data_received),
                     plugin);
  }
  g_object_set_data_full(G_OBJECT(registrar), kPluginDataKey, plugin,
                         destroy_plugin);
}
