#include "rein_player_backend_plugin.h"

#include "backend_texture.h"

namespace {

void handle_method_call(FlMethodChannel* channel,
                       FlMethodCall* method_call,
                       gpointer user_data) {
  g_autoptr(FlMethodResponse) response = nullptr;
  const gchar* method = fl_method_call_get_name(method_call);

  if (g_str_equal(method, "setBackend") ||
      g_str_equal(method, "open") ||
      g_str_equal(method, "play") ||
      g_str_equal(method, "pause") ||
      g_str_equal(method, "stop") ||
      g_str_equal(method, "seek") ||
      g_str_equal(method, "setVolume") ||
      g_str_equal(method, "setBrightness") ||
      g_str_equal(method, "setContrast") ||
      g_str_equal(method, "setSaturation") ||
      g_str_equal(method, "setHue")) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else {
    g_autoptr(FlMethodErrorResponse) error =
        fl_method_error_response_new("not_implemented",
                                     "Native backend method is not implemented",
                                     nullptr);
    response = FL_METHOD_RESPONSE(error);
  }

  fl_method_call_respond(method_call, response, nullptr);
}

}  // namespace

void rein_player_backend_plugin_register_with_registrar(
    FlPluginRegistrar* registrar) {
  g_return_if_fail(FL_IS_PLUGIN_REGISTRAR(registrar));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      fl_plugin_registrar_get_messenger(registrar),
      "rein_player/backend",
      FL_METHOD_CODEC(codec));

  fl_method_channel_set_method_call_handler(
      channel, handle_method_call, nullptr, nullptr);

  FlTextureRegistrar* texture_registrar =
      fl_plugin_registrar_get_texture_registrar(registrar);
  backend_texture_register(texture_registrar);
}
