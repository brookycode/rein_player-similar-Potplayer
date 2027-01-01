# PotPlayer Preferences screenshot inventory

## Evidence and page numbering

Primary evidence is the **742 PNG images** in
[`PotPlayer/Preferences/`](../../PotPlayer/Preferences/), numbered one-based
after `find PotPlayer/Preferences -type f -name '*.png' | sort -V`. The
corresponding [`Preferences.txt`](../../PotPlayer/Preferences.txt) has 742
`HALAMAN` page markers, 001–742, which cross-check the image count and order.
[`Preferences.pdf`](../../PotPlayer/Preferences.pdf) is a separate artifact;
its page count is not used here.

The OCR text is a search aid, not a substitute for reading the screenshots:
some labels and values are garbled, spatial relationships are lost, and
checkbox marks are not always distinguishable in OCR. I visually checked
representative pages and use screenshot-only state where legible; I did not
visually verify every image. Any uncertain value is identified as uncertain
instead of being asserted. The title identifies the selected preset as
`*Default preset`, but neither the title nor a visible checked option proves
that a state is a factory default. All values and marks below describe what
the captured UI shows, not PotPlayer defaults or Rein Player defaults.

## Complete image-page coverage

The ranges below are inclusive and contiguous. Their union is pages 001–742;
no image pages are omitted. Rows group views of the same dialog or subtree,
not necessarily identical screenshots.

| Image page(s) | Menu, dialog, tab, and visible content |
|---|---|
| 001–007 | **Preferences > General > General Settings.** The top selectors show `*Default preset`, interface language, stay-on-top, behavior when files open, taskbar/tray icon, multiple instances, and update checks. Page 001 visibly shows `Auto select (recommended)`, `Never`, `Add together similar files to playlist`, `Show taskbar icon only`, `Enable: Allow more than one PotPlayer instance`, and `Always (Recommended)` for update checks; **Auto download files if an update is available** is checked. The checkbox grid includes fixed position, hide when minimized, pause on minimize/focus loss/screen lock, center resizing, recent items, ignore focus, drag-and-drop, `.ini` storage, save-on-pause, tooltips, edge snapping, taskbar features, system media controls, window size on close, non-overlapping instances, startup, and inactive chat area. On p. 001, legible checked marks include hide-all-when-minimized, advanced drag-and-drop interaction, show tooltips, snap to edge/window, enhanced taskbar features, system media transport control, non-overlapping multiple instances, and place browsers in inactive chat area; most other clearly visible boxes are empty. The screen-lock mark is filled/ambiguous and is not classified as checked. Pages 002–007 open or vary the General selectors (including interface language, when files open, taskbar/tray icon, instances, and update behavior); OCR does not establish every dropdown choice in those captures. |
| 008–010 | **Preferences > General > Startup.** Window Position shows `Last used position`, with position fields `0 × 0`; Window Size shows `Default size`, with `320 × 240`. `Restore window to its last state (Maximized/Minimized/Normal)` and `Play the last played item` are unchecked on the legible view. The other captures open the relevant choices; they do not establish a default. |
| 011 | **Preferences > General > Keyboard.** Hotkeys table columns are `Global`, `Hotkey`, and `Action`; no row is legible in the captured table. `Disable default hotkeys` is unchecked. In Multimedia Keyboard settings, support is checked, global media control keys and volume control keys are unchecked, and navigation keys are checked. |
| 012–089 | **Custom Hotkey (Keyboard Shortcut) dialog**, reached from General > Keyboard. It has a `Global hotkey (The key can be used from any environment)` checkbox, a Hotkey selector, action tree, and OK/Cancel. The global checkbox is empty and the Hotkey field appears blank on the sampled dialog (p. 012). The action tree includes Do nothing, Context menu, Take focus, Navigate, Open, Tools, Album/Favorites, Close Playback, Visualization, TV/DVD/BDA, DVD Control, Playback, Subtitles, Video, and Audio. Scrolled/expanded views include playback, playlist, subtitle, and audio/video actions and language choices. `F3` is visible for Navigate in the tree. The OCR does not reliably recover every action/shortcut pairing in these pages. |
| 090–149 | **Custom Hotkey action tree, continued.** Visible branches and option lists include Video Renderer choices (Auto select, VMR 7/9 windowed and renderless, EVR, EVR Custom Presenter, Haali, Madshi, MPC, built-in Direct3D 9/11, and OpenGL test renderer); video aspect/crop and window sizing; 3D and 360° modes; and audio renderer/equalizer/sync/effects actions. These are items in the hotkey action chooser, not proof the corresponding renderer is active. Lists are scrolled and some selected values cannot be read with confidence. |
| 150–178 | **Custom Hotkey action tree, continued.** The list shows skin/window, logo, OSD, touch, navigation, and miscellaneous actions. Page 178 visibly shows `Fullscreen (Keep AR)` — `Enter`, `Fullscreen (Stretch)` — `Ctrl+Enter`, `Preferences` — `F5`, `Playlist` — `F6`, `Control Panel` — `F7`, `Playback/System Info` — `Ctrl+F1`, `About` — `F1`, and `Exit` — `Alt+F4`. Earlier list captures also show `Interface Language` — `Shift+L` and `Navigate` — `F3`. These are displayed mappings in the captured action list, not claims about app defaults or a complete keyboard map. |
| 179–199 | **Preferences > General > Mouse.** `Operate the action 'Left Button - Single Click' in the video area only` is checked. Prevent dragging outside the title bar, Alt/Ctrl/Shift+mouse-drag pan/zoom/stretch, Alt+Ctrl+mouse-drag subtitle position, and triggering wheel/X-button actions on press are unchecked. Visible assignments include left single click `Do nothing`, left double click `Play/Pause playback`, left double-click in left/right area `Default operation`, right single click `Context menu`, and X Button 1 single click `5 Sec. Backward`; other button, wheel, and drag assignments are configurable. The open action menu shows fullscreen/restore, play/pause, item navigation, seek, speed, playlist/browser, broadcast, frame, volume, and subtitle-position actions. |
| 200–229 | **Preferences > General > Touch.** `Enable Touch Feature (requires at least Windows 7)` is checked in the sampled view; swipe action is `Operate during playback only (Recommended)`. Visible mappings include one-finger left/right `5 Sec. Backward/Forward`, drag left/right `Seek`, swipe up/down `Increase/Decrease Volume`, drag up/down `Volume Control`, double-finger tap `Fullscreen (Keep AR)/Restore`, and double-finger swipes `30 Sec. Backward/Forward`. Further single-, double-, and three-finger gestures and mapped playback actions continue through this range. These are Windows-oriented controls as named in the dialog. |
| 230–259 | **Preferences > General > XInput (Xbox 360 Controller).** `Enable XInput` and `Operate only when PotPlayer has Focus` are unchecked in the sampled view; mouse emulation is `Right Thumb stick (Recommended)`. D-pad mappings show keyboard arrows; the Start button shows `Keyboard: Enter (Recommended)`. The open button-action list includes fullscreen/restore, maximize, play/pause, next/previous, jump forward/backward, default/last speed, speed adjustment, playlist/browser/broadcast toggles, frame jumps, volume and subtitle-position changes, and `Do nothing`. Other controller button mappings are visible in scrolled views. |
| 260–269 | **Preferences > General > Skins.** Skin selector shows `Default Skin - Default.dsf`; context-menu design/style and touch feature are selectable. The context-menu-style dropdown shows Auto select, System default, and skin-defined styles. The visible size selector shows `125%`. `Enable window animations` is checked. Visible unchecked options include system dark mode, auto-hide main skin while video is active, auto-resize video area for fullscreen pop-ups, use video skin at startup, disable skin-mode switching, remember per-mode window position/size, keep window size across modes, reverse elapsed/remaining time, and correct times for playback speed. |
| 270–279 | **Preferences > General > Skin Advanced / Logo and adjacent General options.** Scrolled views show skin-related window/OSD/logo controls and settings such as automatic hiding, transparency/opacity, logo while playback is off or starting, and on-screen control. Some labels are only partially recovered by OCR; exact checkbox/value state is not asserted where the mark or text is unclear. |
| 280–289 | **Preferences > General > Navigation.** Visible controls include Home Folder, font face `Segoe UI`, font size `18`, line spacing `6`, and a custom window size of `80%`; the size menu lists 640×480, 800×600, 1024×768, 1280×1024, 1920×1080, Fullscreen, and Custom. `Add all supported files in the navigation path to playlist` and the tree/list options for Favorites, Current playlist, Recent item list, Libraries, Bookmarks/Chapters, and time-, marker-, and subtitle-based scenes are checked in the sampled image. Desktop, Downloads, Videos, Music, and Network are checked among location sources; other location choices are unchecked or unavailable. |
| 290–319 | **Preferences > Playback.** Main settings include default window size `1.0× video output`, default aspect ratio `Do not use`, audio-speed control, speed step `0.1`, playback-failure behavior, process priority `Above Normal`, video/audio repeat `Disable`, and shuffle controls (unchecked in the sampled page). Visible checked options include open file using worker thread, prevent screen saver, hide mouse cursor during playback, auto-rotate based on metadata, auto-retitle based on metadata, and show bookmark/chapter markers. Remember-position, external-audio loading, load previous/next, centered startup, close-at-playlist-end, send-to-Recycle-Bin, thumbnail preview, tooltip, and pause-when-seeking options are shown; several are unchecked. The range also covers Advanced, Visualization, Time Jump, Preview, Aspect Ratio, Window Size Control, Fullscreen Mode, and Playlist. |
| 320–329 | **Preferences > Playback > Preview / scene browser settings.** Time-, marker-, and subtitle-based Scene Browser controls include size `160`, opacity `100%`, scrollbar type `Auto`; transparent-background and prompt-related boxes are checked in the visible sections. Adjacent pages show other Playback sub-tabs. |
| 330–349 | **Preferences > Subtitles > Subtitle Settings.** Tabs/subsections include Font Style, Fade/3D/Location, Subtitle Searching, and Word Searching. Visible selectors show output `Display on Overlay/VMR/EVR surface`, display engine `Use default engine`, font rendering `GDI - High compatibility, reasonable speed`, and ASS/SSA style `Use style defined in subtitle`. `Show subtitles`, smooth output, center alignment, loading external font files, online-video subtitle processing, matching-filename-only loading, and bitmap subtitles outside the video are checked in the sampled page; text subtitles inside the video is selected. `Force subs to display under the video`, manual bitmap placement, `<BR>` handling, subtitle animation, time-offset adjustment, and whitespace cleanup options are visible, with several unchecked. Lower controls include texture resolution, bitmap scale, and position. The appearance is a Windows GDI/VMR/EVR-oriented screen. |
| 350–359 | **Preferences > Subtitles > searching/browser/language and sync options.** OCR shows subtitle-search usage, browser, language/sync/other settings and subtitle-source controls. Text is too noisy to assert exact per-option values or marks for every image in this range. |
| 360–379 | **Preferences > Device > Screen Capture and adjacent Device tabs.** The sampled Screen Capture view shows method `Fixed Area Capture (via DXGI 1.2 in Win8 and above)`, resolution `1280 × 720`, `30 FPS (Recommended)`, disabled Show/Set Capture Area buttons, blank Device/Input selectors, and `Preview audio` unchecked. Other Device branches include Webcam, Analog TV (WDM), Digital TV (BDA), TV Channels, and EPG. The DXGI capture method is explicitly Windows-specific. |
| 380–399 | **Preferences > Device > EPG / TV and location options.** EPG source, navigator, and language selectors/list are visible, including long language lists; channel and TV-device settings continue. OCR cannot establish a full list selection or factory default. |
| 400–419 | **Preferences > Device > EPG and DVD/Blu-ray settings.** Captures include the EPG language list and DVD/Blu-ray playback/navigation controls. The visible language names are option-list entries, not a claim that any one language is selected. |
| 420–429 | **Filter Management dialog** opened from Filter Control. It shows a DirectShow Filter List with checked entries including MP3 Decoder DMO, MPEG Audio/Video Decoder, Microsoft DTV-DVD Video Decoder, Mpeg4s Decoder DMO, WMVideo Decoder DMO, AVI Splitter, MPEG-I Stream Splitter, MPEG-2 Demultiplexer/Splitter, WMAudio Decoder DMO, WMAPro over S/PDIF DMO, WMV Screen Decoder DMO, WMSpeech Decoder DMO, and Wave Parser. Separate Source/Splitter, Video Decoder, and Audio Decoder format lists are visible, mostly unchecked. Buttons include Scan, Add external filter, Add registered filter, Delete, and Filter information. This is the Windows DirectShow filter manager. |
| 430–439 | **Preferences > Filter Control > Source/Splitter.** Format rows include AVI, ASF, Matroska, MPEG1, MPEG2 PS/TS, MP4/MOV, OGG/OGM, FLV, and Real. Visible fields are set to built-in recommended source/splitters; the Matroska dropdown shows `Built-in MKV Source/Splitter (Recommended)` and `FFmpeg MKV Source/Splitter`. Settings and Filter Management buttons are visible. |
| 440–459 | **Preferences > Filter Control > OpenCodec.** Introductory text describes optional hardware acceleration and external filters and recommends current graphics drivers. Intel, NVIDIA, AMD, System MFT, and System DMO decoder/encoder presentation selectors are visible. A dropdown offers Enable only if supported, Always show selection, and Disable/do not show selection (Recommended); visible selectors show the disable/recommended choice. Restart-to-apply text is present. |
| 460–479 | **Preferences > Filter Control > Video Decoder.** Codec rows include MPEG1/2, XVID, DIVX, H.264, AVC1, H.265/HEVC, WMV1–3, and VC-1, with `Built-in Decoder (Recommended)` visible; a dropdown also offers `System Default`. Buttons open Built-in Video Codec/DXVA settings and Filter Management. |
| 480–519 | **Built-in Video Decoder Configuration dialog.** Options include output queue (checked), frame-rate reduction and TV/movie interlacing (unchecked), stream aspect ratio (mark appears filled/ambiguous), and closed captioning (unchecked). DXVA hardware acceleration is unchecked; `Prioritize D3D11 DXVA` is disabled, resolution limit is Auto, and the DXVA codec controls list H.264/AVC1, H.265/HEVC, VP9, AV1, and other formats. H.264 compatibility, FFmpeg DXVA priority, and DXVA2 copy-back selectors are shown. DXVA and Direct3D are Windows APIs; a Linux implementation must not claim parity by reusing these labels. |
| 520–539 | **Preferences > Filter Control > Audio Decoder.** Format rows include MP1/2/3, AAC/LATM, AC3/EAC3, TrueHD, MLP, DTS, DVD LPCM, and Blu-ray LPCM. `Built-in Decoder (Recommended)` is shown; the MP2 dropdown also shows `System Default`. Built-in Audio Codec/Pass-through Settings and Filter Management buttons are visible. |
| 540–559 | **Built-in Audio Decoder Configuration dialog.** Decoder selectors include FFmpeg/built-in decoders. `Apply DRC for AC3, E-AC3 Decoders` is unchecked; `Prioritize FFmpeg Float Decoder` and `Enable (Pass-through/Bitstreaming)` are checked. AC3/EAC3/TrueHD/DTS/DTS-HD pass-through rows show `Disable`; Compatible connection and Use only 48000Hz for DTS/AC3 are checked, IEC61937 and the additional 48000Hz option are unchecked in the sampled view. |
| 560–579 | **Filter Management / decoder and filter-priority views.** Visible controls include DirectShow filter list, source/splitter, video/audio decoder format lists, and overall or preset-specific filter priority. The entries and selected priority vary by page; OCR alone does not establish all marks or chosen priorities. |
| 580–589 | **Preferences > Video > Video Output.** Renderer selector shows `Auto (Recommended)`; other controls include VMR Surface, Direct3D Render Device/Presentation, resizer, buffers, surface format, 10-bit output, exclusive fullscreen mode, background color, VMR mixing, vertical sync, color range, HDR, and overlay mixer settings. The renderer/Direct3D/VMR controls refer to Windows graphics APIs. |
| 590–599 | **Preferences > Video > Pixel Shaders.** Visible checkboxes include YCGCo colorspace correction and SMPTE ST 2084 HDR correction checked, Display ICC color-gamut correction and SMPTE ST 2086 HDR correction unchecked; SDR luminance control and tone-mapping type are shown, with HDR10+ dynamic tone mapping checked. Pre-/post-resize shader lists and Stack buttons are visible; `Enable` is checked for each shader stage. |
| 600–609 | **Preferences > Video > 3D Mode.** H.264 MVC 3D decoder support is unchecked; output mode shows `Individual View: SBS (Side by Side)`. 3D Video Mode dropdown shows Disable, Enable, and Auto enable, with Auto enable selected in the open list. Input source is SBS, X/Y offsets are 0, full-resolution and swap-left/right are unchecked, output is `3D to 2D (Left or Top Image)`, and auto-detect by filename suffix is unchecked. |
| 610–619 | **Preferences > Video > Resize.** Resize-video mode shows Always; resizer list is open with Fast Bilinear (Recommended), Bilinear, Bicubic, Gauss, Lanczos, and Spline. Interlaced mode is Disabled (Recommended). The screenshot shows size controls and `Specify size` selected at `640 × 480`, with automatic vertical-size calculation checked. |
| 620–629 | **Preferences > Video > Deinterlacing.** Deinterlace method and field-order controls are shown, with automatic/recommended and forced field-order choices. Page text is partially degraded; exact selected fields are not claimed unless legible in the screenshot. |
| 630–639 | **Preferences > Video > Extend/Crop, Levels/Offset, Effects, AviSynth, and VapourSynth.** Screens show video processing controls and external script/filter panels, including Enable processing, progressive-frame handling, reset-on-seek, fast output, delay/buffer controls, Load script, Save, and a script editor. The explanatory text warns that AviSynth processing limits output colorspace and prevents video resizing. Script content/values are not transcribed from OCR. |
| 640–649 | **Preferences > Audio > Audio Output.** Audio Renderer shows Auto (Recommended), and Pass-through Renderer shows Default output device. Its open list includes Default DirectSound Device, Default WaveOut Device, Built-in DirectSound Audio Renderer (Crossfade), Built-in WASAPI Audio Renderer, and null renderers. Speaker, sample-rate, resampling, output format/bitrate, mixer, headphone/Dolby decoder and LFE controls are visible. DirectSound and WASAPI are Windows APIs. |
| 650–659 | **Preferences > Audio > Equalizer.** Enable is unchecked; preset selector shows `Techno`; ten bands (60, 170, 310, 600, 1K, 3K, 6K, 12K, 14K, 16K) display `0` in the sampled page. |
| 660–679 | **Preferences > Audio > Normalizer/Freeverb, Crystality/Noise Reduction, Language/Sync/Other, and Winamp DSP Plugins.** These pages show audio effect, renderer/decoder, synchronization, and plugin controls. OCR labels and state marks are incomplete; do not infer factory settings or exact values from this text. |
| 680–689 | **Preferences > Extensions.** The page explains external AngelCode scripts and warns extensions can cause instability. `Use JIT (Just-In-Time) Compiler` and check-for-updates-at-startup are unchecked in the sampled page. The filename/status list includes subtitle-search and translation scripts/icons, with visible status `Up to date`; Check for updates and Update/Install buttons are shown. |
| 690–699 | **Preferences > Extensions > Subtitle Searching.** Online Subtitle Database controls show Auto search `Never` and After searching `Do nothing` in the OCR; a Windows Explorer window overlays the Preferences dialog and displays the Subtitle Search extension folder and script/icon files (e.g. OpenSubtitle, podnapisi, SubDL, titlovi, ysubs). The path and files are the captured machine state, not a packaged default. |
| 700–709 | **Preferences > Extensions > Subtitle Translation.** Auto translation shows `Do not use`; screen placement shows `Show translation only`; translation engine shows `Google translate`. The provider table includes DeepL, Google, Libre, LM Studio, Naver, and Yandex. Source language shows Auto detect, and translation language shows English / `en`. The visible language menu lists many languages. Provider/account configuration is not established by these screenshots. |
| 710–719 | **Preferences > Extensions > Tools.** Broadcast List URL is blank; script selector shows Auto. A numbered script source/editor is visible, including broadcast-site selectors and code. Script contents are not inferred beyond legible strings. |
| 720–729 | **Preferences > Extensions > Web Account / source editor.** The visible pane is a long numbered JavaScript-like script, with variables/functions and URL/event handling; OCR is not sufficiently reliable to characterize its full behavior. No account value or selected provider is established. |
| 730–739 | **Preferences > Location.** Home and storage-folder fields are visible for OpenBox, Temp, Playlist, Whisper Model, WebView2 Data, Image, Video, Audio, Stream, and Broadcast. The captured paths begin under `C:\Users\Administrator\AppData\Roaming\PotPlayer`; optional “Store [media] files into play folders (if available)” boxes are shown unchecked. These Windows paths are machine-specific screenshot state, not Linux paths or defaults. |
| 740–741 | **Screen saver settings dialog > Monitor 1.** Display Adapter and Resolution Info shows `Microsoft Basic Render Driver`. Five file/folder slots are blank; File type(s) to process shows `Video`, volume `0%`, Random screen saver and Display local time are checked, and Reboot the system at 12:00 AM is unchecked. A time-format selector and green font-color swatch are visible; no selected time format is established. |
| 742 | **Preferences > Screen Saver.** The parent Screen Saver settings page is visible behind/after the dialog; OCR identifies file types to process and Time Info / Display local time. No additional setting state is inferred from OCR. |

### Shortcut details visible in screenshot action lists

The Keyboard and Custom Hotkey pages are an action-tree editor, not just a
list of the built-in menu shortcuts. Among the clearly legible mappings,
besides those in the page table, the tree shows examples such as `F3` for
Navigate and `Shift+L` for Interface Language. The action tree has Open,
Tools, Album/Favorites, Playback, Subtitles, Video, Audio, TV/DVD/BDA,
Visualization, Skin, Misc, Frame Size, Aspect Ratio, Window Size, and other
branches. It includes configurable actions for seek/speed, tracks, subtitles,
volume, renderer and video modes, window size, and navigation. The screenshots
show different scroll positions and expanded options; OCR does not reliably
reconstruct every row/key pairing, so this inventory does not claim that it
does.

## Linux `.deb` feasibility and implementation status

The captured Preferences UI is PotPlayer's Windows configuration surface; it
is not a Linux implementation specification. Rein Player already has distinct
Linux settings and backend abstractions. Existing controls should be reused
where they cover the same user need; this inventory does not recommend
duplicating working features or changing them for visual parity.

| Preference family | Linux status / feasibility from this repository |
|---|---|
| General, startup, playlist, and file handling | Linux Preferences now includes persisted theme choice, update notices (release page only; users install through apt), play-last-local-media, pause-on-minimize/focus-loss, restore-last-size/maximized-state, and optional system media/tray integration. Existing language, double-click, open-action, backend, stay-on-top, and playlist settings remain in place. Window position restore, Windows `.ini`/Registry/startup behavior, and the captured Windows paths are not claimed. |
| Keyboard, mouse, touch, XInput | `lib/features/settings/views/keyboard_bindings_modal.dart` and `lib/features/settings/controller/keyboard_preferences_controller.dart` retain remappable in-app shortcuts. The optional global media keys use the desktop GlobalShortcuts portal only; no X11 fallback is used. Mouse single-click/wheel actions and one-finger touch swipes are configurable. Xbox/XInput and the screenshot's larger Windows gesture/button action matrix are not claimed. Portal/global controls require a supporting desktop portal and the user may reject shortcut binding. |
| Playback and navigation | Existing settings are in `lib/features/settings/views/playback_settings_modal.dart`, `lib/features/player_frame/views/navigator_settings_dialog.dart`, and `lib/features/player_frame/views/navigator_dialog.dart`; stored values are in `lib/features/settings/models/settings.dart`. The settings surface includes repeat/shuffle, position retention, external audio, seek previews/tooltips, pause-on-seek, screen-saver inhibition, startup/window policies, scene/navigation, bookmarks/chapters, and the Linux-specific dialogs. Windows worker-thread/process priority, shell actions, and independent audio-stream/video-stream repeat remain unimplemented or inapplicable. |
| Subtitles | Existing Linux-capable subtitle settings and actions are in `lib/features/settings/views/subtitle_settings_modal.dart`, `subtitle_browser_dialog.dart`, `subtitle_translation_dialog.dart`, and the subtitle controller/models. The PotPlayer GDI renderer, VMR/EVR placement, Windows font/rendering details, extension scripts, and provider/account states are not exact Linux equivalents. Reuse the current subtitle styling, search, translation, and loading controls; provider setup is separate from the screenshot list. |
| Device capture, TV and disc | The captured DXGI screen-capture method and WDM/BDA/EPG controls are Windows-specific. Linux has separate implementation surfaces (`linux_media_input_dialog.dart`, `linux_dvb_dialog.dart`, `linux_disc_settings_dialog.dart`, and `linux_disc_navigation_dialog.dart`); these are Linux alternatives, not DXGI/WDM/BDA parity. The native backend also contains portal/PipeWire capture code in `linux/rein_player_backend_plugin.cc`. |
| Filters, codecs, rendering, audio | DirectShow, OpenCodec vendor paths, DXVA/D3D11, Direct3D render devices, VMR/EVR, DirectSound, and WASAPI are Windows APIs or Windows-specific components. Linux Preferences links to the existing MPV/GStreamer/VLC video and audio settings, MPV video effects, resizing/cropping, and frame/thumbnail options. These are Linux-native alternatives, not one-to-one DirectShow/DXVA choices. |
| Extensions, paths, screen saver | PotPlayer AngelCode/Winamp scripts are not run: the screenshots do not establish their safety or Linux compatibility. Linux Locations links expose existing navigator home-folder, subtitle search-path, and capture-output-directory settings; temporary/cache paths remain app/platform managed. Screen-saver inhibition uses the active Linux desktop session and reports unsupported services. The Windows `C:\\Users\\...` values are not imported. |

### Dependencies and scope

Rein Player's Linux Preferences hub opens with **F5** or the Preferences menu.
It includes General, Keyboard, Playback, Subtitles, Video, Audio, Window,
Locations, Linux Devices, and Advanced sections and links to the owning settings
dialogs rather than duplicating their state. New opt-in controls cover update
notices, local-media/window restoration, focus/minimize pause, screen-saver
inhibition, MPRIS, portal global media shortcuts, StatusNotifier tray behavior,
mouse/touch actions, and theme mode. Video and audio links expose the existing
Linux-capable renderer/backend controls. The hub is not a port of all 742
captured PotPlayer pages. Window position restore, the optional tray requires a
compatible StatusNotifier host (GNOME may require its AppIndicator extension),
and global shortcuts require desktop-portal support. The existing **Ctrl+F5**
aspect-ratio shortcut is preserved. Windows-only APIs and unsupported backend
controls remain gaps, not fabricated controls. Theme mode switches Flutter's
Material theme; custom player surfaces still use the existing dark palette and
are not claimed as a complete light-theme redesign.

New Dart dependencies are `dbus` (apt package: none; it speaks to the user's
existing session bus) and `tray_manager` (apt package: none at runtime).
Building the tray plugin on Linux requires the build-only apt packages
`libx11-dev` and `libxi-dev`; `libgtk-3-dev` is already part of the build
requirements. The `.deb` adds no runtime apt dependency for these preference
features. Existing Linux code/build evidence includes `gtk+-3.0`,
GStreamer, VLC, libsecret, libbluray, and WebKitGTK pkg-config modules in
`linux/CMakeLists.txt`. Native backend comments identify optional GStreamer
elements and their apt packages when those corresponding capture/recording
paths are used: `gstreamer1.0-pipewire`, `gstreamer1.0-plugins-base`,
`gstreamer1.0-plugins-good`, `gstreamer1.0-plugins-bad`,
`gstreamer1.0-plugins-ugly`, `gstreamer1.0-libav`, and
`gstreamer1.0-alsa` (`linux/rein_player_backend_plugin.cc`). These are
existing/feature-specific Linux runtime possibilities, not a proposal to add
them for PotPlayer-style Preferences. Build-time headers are separate from
runtime `.deb` dependencies. In particular, do not add DirectShow, DXVA,
Direct3D, DirectSound, WASAPI, Windows path, or XInput assumptions to the
Linux package.

### Validation and manual checks

Validation used the repository's Flutter 3.50.4 Linux CI SDK and Linux build
dependencies:

- `flutter test --concurrency=1`: all 355 tests passed, including
  `linux_preferences_test.dart`. Serial execution avoids an existing
  cross-suite storage teardown race observed with parallel test workers.
- `flutter analyze`: no warnings or errors; 115 informational notices remain,
  primarily Flutter Material API deprecations across existing UI files.
- `flutter build linux --release`: passed.
- `./dist/build.sh deb`: passed; `dpkg-deb` confirmed the package metadata and
  dependency list. No new runtime apt package was added. `libx11-dev` and
  `libxi-dev` are build-only packages required by the tray plugin.

Manual desktop validation is still required on actual Linux sessions:

1. Open Preferences with F5 and the Main menu. Change theme and General
   settings, restart, and confirm persisted values and unchanged Ctrl+F5
   aspect-ratio behavior.
2. Enable screen-saver inhibition, play and pause media, then verify the
   desktop's screen saver resumes after playback pauses or stops. Test on a
   session exposing a supported inhibition service.
3. Enable global shortcuts on a portal-capable desktop; approve and reject
   the request in separate runs. Verify media and volume actions when enabled
   and that the setting is reset after rejection.
4. On a StatusNotifier desktop, enable the tray, hide the window by closing it,
   show it from the tray menu, test playback actions, and quit from the tray.
   Also verify graceful failure when no tray host is available. GNOME may
   require its AppIndicator extension.
5. Test startup restoration for normal, resized, and maximized windows and
   optional local-file playback; verify a missing last file does not prevent
   app startup. Check window behavior under both X11 and Wayland.
6. Exercise mouse click/wheel and touch swipe settings, update checks, and
   MPRIS from the desktop media controls. Confirm unsupported portal/backend
   behavior is surfaced and existing playback defaults remain intact.

## Verifiable source references

- Settings values and Linux/backend-specific options:
  `lib/features/settings/models/settings.dart`,
  `lib/features/settings/controller/settings_controller.dart`.
- Preferences hub and Linux desktop integrations:
  `lib/features/settings/views/preferences_dialog.dart`,
  `lib/features/settings/controller/linux_mpris_controller.dart`,
  `lib/features/settings/controller/linux_global_shortcuts_controller.dart`,
  `lib/features/settings/controller/linux_tray_controller.dart`,
  `lib/features/settings/controller/linux_update_check_service.dart`.
- Startup/window behavior and screen-saver integration:
  `lib/main.dart`, `lib/features/player_frame/controller/window_controller.dart`,
  `lib/features/playback/controller/video_and_controls_controller.dart`,
  `linux/rein_player_backend_plugin.cc`.
- Keyboard preferences and event handling:
  `lib/features/settings/views/keyboard_bindings_modal.dart`,
  `lib/features/settings/controller/keyboard_preferences_controller.dart`,
  `lib/features/player_frame/controller/keyboard_shortcut_controller.dart`.
- Playback and subtitle settings:
  `lib/features/settings/views/playback_settings_modal.dart`,
  `lib/features/settings/views/subtitle_settings_modal.dart`,
  `lib/features/settings/views/subtitle_translation_dialog.dart`.
- Video/audio options:
  `lib/features/settings/views/video_effects_settings_dialog.dart`,
  `lib/features/settings/views/gstreamer_shader_stack_dialog.dart`,
  `lib/features/settings/views/control_panel_modal.dart`.
- Linux media input, DVB and disc settings:
  `lib/features/settings/views/linux_media_input_dialog.dart`,
  `lib/features/settings/views/linux_dvb_dialog.dart`,
  `lib/features/settings/views/linux_disc_settings_dialog.dart`,
  `lib/features/settings/views/linux_disc_navigation_dialog.dart`.
- Native Linux dependencies/backend:
  `linux/CMakeLists.txt`, `linux/rein_player_backend_plugin.cc`.
