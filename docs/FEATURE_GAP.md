# PotPlayer feature gap — Debian/Ubuntu `.deb`

## Scope and evidence

This comparison is limited to Linux `.deb` and `.AppImage` packaging.
Windows-only, macOS, Snap, Flatpak, Arch/AUR, and other portable packaging
are excluded. The
reference material is in `PotPlayer/` (18 PDFs plus screenshot folders); the
checked-in spelling is case-sensitive. For Main, the source of truth is the
81 PNGs in [`PotPlayer/Main/`](../PotPlayer/Main/) and their matching
`HALAMAN 001`–`HALAMAN 081` OCR entries in [`PotPlayer/Main.txt`](../PotPlayer/Main.txt).
The separate [`PotPlayer/Main.pdf`](../PotPlayer/Main.pdf) is not used to number
or count those Main screenshots. The Video screenshot set contains 105 pages,
Tools 15, Audio 67, and Filters 145. The PDFs are screenshot-based and have no
searchable text layer. Any legacy `Main.pdf p. N` citation below refers to
image N in `PotPlayer/Main/`, not to PDF pagination. See
[`inventory/Main.md`](inventory/Main.md),
[`inventory/Open.md`](inventory/Open.md),
[`inventory/Navigate.md`](inventory/Navigate.md),
[`inventory/Album-or-Favorite.md`](inventory/Album-or-Favorite.md),
[`inventory/Playback.md`](inventory/Playback.md),
[`inventory/Playlist.md`](inventory/Playlist.md),
[`inventory/Video.md`](inventory/Video.md),
[`inventory/Aspect-Ratio.md`](inventory/Aspect-Ratio.md),
[`inventory/Frame-Size.md`](inventory/Frame-Size.md),
[`inventory/Window-Size.md`](inventory/Window-Size.md),
[`inventory/Audio.md`](inventory/Audio.md),
[`inventory/Filters.md`](inventory/Filters.md),
[`inventory/Skins.md`](inventory/Skins.md),
[`inventory/Misc.md`](inventory/Misc.md),
[`inventory/Preferences.md`](inventory/Preferences.md),
[`inventory/Tools.md`](inventory/Tools.md),
[`inventory/Subtitles.md`](inventory/Subtitles.md), and
[`inventory/System-Info.md`](inventory/System-Info.md) for the corresponding
per-group screenshot inventories.

Status means code-level support, not that a screenshot/menu entry exists:

- **Ada**: implemented in the tracked Linux-capable application code.
- **Sebagian**: part of the feature exists; the PotPlayer behavior set is not
  complete or relevant paths are not wired.
- **Belum**: no corresponding implementation found.
- **Tidak bisa di Linux**: exact Windows-specific behavior/API has no Linux
  counterpart; a functional alternative may still be possible.

Evidence below comes from Dart sources, `pubspec.yaml`, the Debian package
control file and `dist/build.sh`—not README claims. The baseline source files
required by current Linux playback, tools, and playlist integrations have
since been restored and wired into the Flutter application. The Navigate
group and the English (US)/Indonesian language restriction are implemented.

## AppImage packaging and latest dependency validation

The latest validation uses Flutter master `3.52.0-0.2.pre`/Dart 3.15 master,
with `material_ui` and `cupertino_ui` replacement APIs. `flutter analyze
--no-fatal-infos` reports no errors, warnings, deprecation notices, or other
informational notices. The full 360-test suite passes, and the Linux release
build passes.

AppImage is built from the complete Flutter Linux release bundle; it does not
use a separate Qt5 or Qt6 frontend. The package stages
`build/linux/x64/release/bundle`, renames the Flutter executable to
`reinplayer`, adds the desktop entry, icon, AppStream metadata, and sets bundle
library paths in `dist/appimage/AppRun`.

`dist/build.sh appimage` validates the application version and release bundle,
downloads `appimagetool` into the repository build directory when it is not
installed, stages `dist/appimage/`, strips bundled `.so` files, and writes
`build/ReinPlayer-<version>-x86_64.AppImage`. The AppImage CI job is enabled in
`ci-fast.yaml`; the stale snap-based AppImage job in `ci.yaml` was replaced
with the same AppImage flow, while retaining that workflow's existing disabled
Linux/build gates.

No Qt 5 or Qt 6 dependency is required or bundled. The AppImage uses the
existing Flutter GTK3/Linux embedder and the same mpv/GStreamer/VLC native
plugin as the Flutter package. It is not a standalone bundle for every host
library: Debian/Ubuntu users still need the GTK/GL/media runtime libraries
provided by their desktop system. Runtime dependency names are inherited from
the Linux application and must be documented separately by package tooling.

Dependency upgrade validation on Flutter 3.50.4/Dart 3.14.4:

- Direct dependencies are resolved to the latest mutually compatible versions
  in `pubspec.yaml` and `pubspec.lock`; no dependency override is used.
- The obsolete `bitsdojo_window`, `desktop_drop`, and `flutter_svg` packages
  were removed. Native GTK drag-and-drop replaces `desktop_drop`;
  `window_manager` 0.7 replaces the old bitsdojo window shell; `jovial_svg`
  1.1.32 replaces flutter_svg and allows `xml` 7.4.
- File-picker calls use the latest `file_picker` 13 static API. Save dialogs
  now receive in-memory bytes and return file URIs according to the current API.
- The Flutter suite passed 360 tests.
- `flutter analyze --no-fatal-infos` passed with no errors or warnings after
  migrating `window_manager` legacy imports, `screen_retriever` legacy imports,
  `FilePicker` static calls, and `flutter_context_menu` widget/callback types.
- `flutter build linux --release` passed and produced
  `build/linux/x64/release/bundle/rein_player`.
- AppImage packaging passed and produced a 16 MB x86-64 AppImage on Ubuntu
  24.04.
- Headless CLI smoke test cannot open GTK on a host with no display; X11 or
  Wayland desktop validation remains required for GUI startup and media
  playback.

## Architecture and build flow verified from source

- The UI is Flutter/Dart organized by feature under `lib/features/`; the
  assembled menu is in
  [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart).
- Keyboard handling is in
  [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart),
  with remappable bindings persisted through the keyboard-preferences
  controller and settings model.
- Playback uses the `media_kit`/mpv player through
  [`video_player.dart`](../lib/core/video_player.dart). Linux also has a native
  Flutter MethodChannel backend in
  [`rein_player_backend_plugin.cc`](../linux/rein_player_backend_plugin.cc)
  for GStreamer and VLC, selected through the playback backend controller.
- The Debian package's runtime apt dependencies are declared in
  [`dist/deb/DEBIAN/control`](../dist/deb/DEBIAN/control). The actual package
  staging/build steps are in [`dist/build.sh`](../dist/build.sh); the active
  Linux release workflow runs `flutter build linux --release` before
  `./dist/build.sh deb` ([`ci-fast.yaml`](../.github/workflows/ci-fast.yaml)).
  The Linux job in [`ci.yaml`](../.github/workflows/ci.yaml) is disabled with
  `if: false`; it is not the active packaging path.
- Package creation removes `build/deb_package`, strips release-bundle
  libraries, and edits the source control file's version in place. Stage 2
  checks those paths and the current version before running it.

## Latest stable SDK validation

The project and Linux CI pins now use Flutter 3.50.4 / Dart 3.14.4. The full
Flutter test suite passed (349 tests), including the focused Aspect Ratio,
Window Size, and shortcut coverage. `flutter analyze --no-fatal-infos` passed
with 112 info-level notices and no analyzer errors or warnings; the default
analyzer exits nonzero on these info notices, including Flutter 3.50's deprecations for
`package:flutter/material.dart`, which recommends migration to
`package:material_ui/material_ui.dart`. The Linux release build and Debian
package build succeeded. `flutter pub get` refreshed the lockfile's
transitive dependencies. `screen_retriever` 0.2.0 was promoted from an
existing transitive dependency to a direct Dart dependency for display work-area
geometry; no new apt dependency was added.

## Feature comparison

| Fitur | Sumber bukti dan halaman/gambar | Status (Linux) | Bukti di kode | Cara implementasi (proposal) | Kesulitan | Prioritas |
|---|---|---|---|---|---|---|
| Main menu, playback/window basics | Main screenshots p. 2; `Playback.pdf` p. 1; `Window Size/` pp. 1–4 | Sebagian; Linux Preferences, system tray, MPRIS, last-window size/maximize restore, Frame Size, Aspect Ratio, fullscreen keep-AR/stretch, and bounded player-window sizing are implemented | [`preferences_dialog.dart`](../lib/features/settings/views/preferences_dialog.dart), [`linux_tray_controller.dart`](../lib/features/settings/controller/linux_tray_controller.dart), and [`linux_mpris_controller.dart`](../lib/features/settings/controller/linux_mpris_controller.dart) provide opt-in Linux desktop integration. Window position restore and auto-playback size thresholds remain absent; Wayland controls placement and may restrict geometry requests. An active GStreamer external video sink cannot receive Flutter presentation transforms; native GStreamer/VLC ratio choices give an mpv-required notice. Skins and Misc are implemented. Tray requires a StatusNotifier host; GNOME may require its AppIndicator extension. `tray_manager` adds Linux build-only apt packages `libx11-dev` and `libxi-dev`; no new `.deb` runtime apt dependency was added. | Preserve default window sizing and opt-in tray behavior; keep output-frame transforms separate from window sizing, Video > Resize, and backend geometry. Treat desktop/compositor placement limits explicitly. | Sedang | P1 |
| Keyboard shortcut configuration | `Main.pdf` p. 2; `Open.pdf` p. 1; `Preferences.pdf` p. 1; `Window Size/` pp. 1–2 | Sebagian; existing remappable in-app bindings plus optional desktop-portal global media shortcuts are implemented | [`keyboard_preferences_controller.dart`](../lib/features/settings/controller/keyboard_preferences_controller.dart) persists remappable bindings. [`linux_global_shortcuts_controller.dart`](../lib/features/settings/controller/linux_global_shortcuts_controller.dart) requests Play/Pause, next/previous, and volume controls through the GlobalShortcuts portal only; no X11 fallback is used. F5 opens Preferences and Ctrl+F5 remains Aspect Ratio. Portal support and user approval are required; Windows shortcut conflicts and key mappings are not copied. | Preserve existing bindings and ordinary text-field input. Verify portal denial, accepting shortcuts, global media actions, and clean disable/session close on a supported desktop. | Rendah–sedang | P1 |
| Open files, URL, folder, clipboard, and default action | `Main.pdf` p. 2; `Open.pdf` pp. 1–8, 13–16, 74–79 | Sebagian; Combine Subtitle kini menerima SRT/WebVTT/ASS/SSA dan menghasilkan SRT; 310 tests, targeted analysis, Linux release build, dan `.deb` build pass; GUI validation pending | [`controls_controller.dart`](../lib/features/playback/controller/controls_controller.dart) opens multiple files/playlists, URLs, folders, clipboard paths/URLs, and the active item; [`open_url_dialog.dart`](../lib/features/settings/views/open_url_dialog.dart) supports validation, file/recent lists, open-file-location, optional clipboard prefill, delete-selected, clear-all, **Store only URLs entered here**, and **Process subtitles**. Process subtitles interprets the entered HTTP(S) URL as a remote SRT/VTT/ASS/SSA subtitle for current mpv playback, limited to 16 MiB; normal URL opening remains unchanged when unchecked. **Combine Subtitle** accepts all four formats and emits sorted SRT; ASS/SSA override styling is not retained. [`subtitle_combiner.dart`](../lib/utils/helpers/subtitle_combiner.dart) parses both SRT/WebVTT cues and ASS/SSA dialogue. Ctrl+Y reopens the active item, or falls back to the most recently successfully loaded item in the current app session and, after restart, the last successfully loaded local absolute path. URL and other scheme-based sources are never persisted. | Preserve existing open/filter/history behavior. Remote subtitle loading and combining are mpv-only; ASS/SSA to SRT conversion intentionally drops override styling. The persisted Ctrl+Y fallback is local-path-only to avoid saving URL credentials. | Sedang | P1 |
| Navigate submenu and Navigator settings | `Main.pdf` p. 2; `Open.pdf` pp. 17–32; `Navigate.pdf` p. 1 | Sebagian (fitur diperluas; runtime validation pending) | [`navigator_dialog.dart`](../lib/features/player_frame/views/navigator_dialog.dart) mempertahankan File, Album, URL, Menu, Subtitle, Remote Servers, Bookmarks, Current File, dan Chapters. Preview hover opsional tetap mati secara default; thumbnail gambar/video lokal dipertahankan, sementara entri album, URL, remote, bookmark, current file, subtitle, dan chapter menampilkan metadata tanpa permintaan jaringan; URL credential/query/fragment disamarkan pada tooltip. Subtitle Navigator tersedia sebagai dialog mandiri lewat tombol dan shortcut remappable Ctrl+Shift+S, selain section lama. Auto-skip judul chapter kini opt-in dan mpv-only; daftar keyword dapat diatur (pisahkan koma, titik koma, atau baris baru), pencocokan tidak peka kapital, dan chapter cocok dilewati ke chapter berikutnya. File thumbnail tetap memakai ffmpeg yang sudah menjadi dependency `.deb`; tidak ada paket apt baru. | Pertahankan default hover dan auto-skip mati. Uji shortcut baru/remap, metadata hover semua section dan redaksi URI, serta auto-skip pada mpv dengan chapter bernama cocok/tidak cocok; pastikan backend lain tidak ikut berubah. Validasi manual masih pending. | Sedang | P1 |
| Remote storage and IPTV sources | `Open.pdf` pp. 1, 9–12 | Sebagian | [`remote_backend.dart`](../lib/core/remote_backend.dart), the remote navigator, [`iptv_service.dart`](../lib/utils/helpers/iptv_service.dart), and the IPTV dialog implement FTP/FTPS/WebDAV/HTTP(S), S3-compatible and configured rclone browsing, plus IPTV M3U/Xtream live channels and XMLTV current/next programs. Explicit Open Remote Storage **Connect** now tests root-directory access before saving the connection; the supplied password is passed in memory and saved to the keyring only after a successful listing. Loopback tests cover authenticated HTTP preflight, FTP passive/active listing, HTTP listing/download, WebDAV PROPFIND, Xtream channel/category requests, and HTTP XMLTV retrieval. XMLTV parsing rejects invalid calendar dates, times, offsets, and trailing data rather than silently normalizing them. S3/rclone/IPTV are Linux additions, not items shown in these Open.pdf screenshots. | Retain curl/keyring/rclone-backed Linux flows. The screenshot's WinInet/FFmpeg FTP access selectors have no direct Linux API equivalent; preserve protocol behavior through the current Linux networking stack. FTPS/TLS, actual S3-compatible providers and configured rclone remotes, and real provider IPTV stream playback still require validation against user-approved test services. Do not use production credentials. No apt dependency was added. | Sedang | P2 |
| Screen capture and Linux camera/TV inputs | `Open.pdf` pp. 1, 33–56; `Tools.pdf` pp. 1–15 | Sebagian (live PIP implemented; Linux release and `.deb` build pass; desktop/hardware validation pending) | The existing `captureScreen` method still saves still images through the Screenshot portal on Wayland or GDK on X11. A separate Open > Live Screen Capture source requests ScreenCast permission through the desktop portal, opens its PipeWire stream in a GStreamer `pipewiresrc` pipeline, and displays RGBA frames through the existing Flutter texture. Tools > Open Live PIP Capture requests one monitor, checks that both saved areas fit its portal-reported position/size, crops them in parallel, and composites the selected primary plus positioned/scaled secondary live in the player viewport. This separate pipeline does not change screenshot/PIP PNG capture or normal one-source Live Screen Capture. Stopping, changing backend/media, cancelling, and plugin teardown close the portal session. [`linux_video_devices.dart`](../lib/utils/helpers/linux_video_devices.dart) enumerates V4L2 cameras/tuners, exposes writable controls, parses discrete supported pixel-format/size/frame-rate modes, and applies a user-selected mode with `v4l2-ctl`; it does not assume a default mode. Device Settings can optionally pair a V4L2 video device with a selected GStreamer `Audio/Source` discovered from installed PipeWire, PulseAudio, or ALSA providers. Audio preview defaults off; enabling it selects the first enumerated source unless the user chooses another. GStreamer runs both inputs in one synchronized pipeline and directs audio to the system default output. Seeking and speed changes are skipped for this live source. This is a separate path; normal video-only V4L2 opening is unchanged. [`linux_dvb.dart`](../lib/utils/helpers/linux_dvb.dart) scans DVB frontends, saves channel configurations, and associates channel names with service IDs; [`linux_dvb_timeshift.dart`](../lib/utils/helpers/linux_dvb_timeshift.dart) parses EIT short-event and extended-event data plus content and parental-rating descriptors, decodes UTF-8/UTF-16BE, ISO-8859-1/15 and common ISO-6937 accents, and displays the extra EPG metadata. Other DVB character tables are visibly replaced for non-ASCII text and remain a limitation. DVB keeps the selected playback backend; `dvb-tools`, `ffmpeg`, and the existing `.deb` HLS plugin dependency supply the pipeline. IPTV XMLTV metadata remains separate. Native compilation uses `gio-unix-2.0` headers from `libglib2.0-dev`; direct PipeWire C APIs are not used, so `libpipewire-0.3-0` and `libpipewire-0.3-dev` are not required as direct app dependencies. **Alt+D** opens Device Settings on Linux through a remappable binding; it does not collide with Ctrl+D (developer log) or Ctrl+Alt+D (Blu-ray). V4L2 A/V, live PIP, and DVB behavior require desktop or physical-device validation. | Keep screenshot capture separate and unchanged. Live desktop capture requires a ScreenCast-capable desktop portal and PipeWire; validate permission, cancellation, teardown, selected-monitor metadata, area bounds, and both Wayland and X11 portal providers. V4L2 modes are limited to discrete capabilities reported by the device; verify on physical hardware. Validate paired A/V source selection and synchronization on hardware; no sync tolerance is claimed. Test DVB EIT parsing, backend HLS playback, seeking, and rolling-buffer retention with a tuner. Do not claim BDA demuxer/CLSID parity or emulate DXGI/DirectDraw/game capture. | Tinggi | P1 |
| V4L2 camera/analog TV timeshift | `Open.pdf` pp. 52–53 | Sebagian (opt-in HLS recorder and seekable playback implemented; physical hardware validation pending) | Device Settings adds an off-by-default Enable timeshift toggle and optional audio-source selection. [`linux_v4l2_timeshift.dart`](../lib/utils/helpers/linux_v4l2_timeshift.dart) starts the independent GStreamer recorder, waits for a valid playlist segment, and stops/cleans it on failure, source change, Stop, or teardown. [`rein_player_backend_plugin.cc`](../linux/rein_player_backend_plugin.cc) encodes V4L2 video as H.264 and optional audio as AAC into an HLS playlist; the selected mpv, VLC, or GStreamer backend opens that playlist without taking over the recorder pipeline. It retains up to 900 segments with a four-second target (about 60 minutes, variable with actual segment duration); there is no byte cap. Runtime uses `gstreamer1.0-plugins-ugly` (`x264enc`), `gstreamer1.0-plugins-bad` (`hlssink2`), and optionally `gstreamer1.0-libav` (`avenc_aac`), all already in the `.deb` dependency list. No apt dependency is added. | Test first-segment startup, seek/continue recording, pause while recording, errors, and cleanup with an actual V4L2 device and optional audio source. No exact PotPlayer buffer-byte limit is claimed. | Sedang | P2 |
| DVD/Blu-ray input and playback settings | `Open.pdf` pp. 1, 41, 57–73 | Sebagian (mpv playlist selection and disc-navigation controls added; physical validation pending) | [`controls_controller.dart`](../lib/features/playback/controller/controls_controller.dart) opens DVD/Blu-ray drives, IFO/MPLS structures, folders, and ISO images; for mpv it sets `dvd-device`/`bluray-device`. Selecting a numeric MPLS file opens `bd://mpls/<ID>` so mpv/libbluray selects that exact playlist; VLC retains its default disc-title behavior. The optional per-disc chooser lists playlist ID, duration, chapter/clip counts, and libbluray's main-title marker; automatic main-title selection remains opt-in and heuristic. The new [`linux_disc_navigation_dialog.dart`](../lib/features/settings/views/linux_disc_navigation_dialog.dart) exposes mpv's `discnav` actions (menu/title menu, Blu-ray popup, directions, select, and previous) only while an optical-disc URI is playing with mpv. It does not claim GStreamer or VLC navigation support; BD-J availability depends on the mpv/libbluray build and disc. [`linux_disc_settings_dialog.dart`](../lib/features/settings/views/linux_disc_settings_dialog.dart) also persists preferred audio language codes, disc-subtitle visibility, and resume policy. `SubtitleController` applies mpv `alang`/`slang` only to disc playback and restores the prior audio preference for ordinary media. `.deb` runtime dependency `libbluray2` pulls `libudfread0`; native build dependency apt package `libbluray-dev` pulls `libudfread-dev`; no new apt dependency is added. GStreamer Blu-ray source/navigation remains unsupported; reliable logo skipping and Blu-ray seamless/normal mode have no implemented mpv equivalent. COM/CLSID is Windows-only and inapplicable. Ctrl+D remains assigned to the developer log. | Preserve existing disc-opening, track, resume, and Ctrl+D behavior. The playlist chooser/main-title heuristic and new mpv navigation controls require physical/disc-image testing; do not claim reliable logo removal, exact main-feature detection, GStreamer navigation, BD-J support on every mpv build, or seamless/normal parity. | Sedang | P2 |
| Windows-only Open APIs and devices | `Open.pdf` pp. 1, 9–12, 33–68, 82–84 | Tidak bisa di Linux (exact Windows APIs) | The screenshots use BDA/HDTV APIs, DXGI/DirectDraw/game-capture modes, WinInet, Windows DVD navigators/CLSID, and a `D:` drive-letter action. Linux implementations use V4L2/DVB, desktop portals, curl, Linux disc sources, and filesystem paths instead. | Keep Linux-native alternatives; do not add compatibility shims that claim exact Windows API or driver parity. | Tinggi | P3 |
| Album and favorites | `Main.pdf` p. 2, 50–63; [`Album or Favorite.pdf`](../PotPlayer/Album%20or%20Favorite.pdf) pp. 1–7; [`inventory`](inventory/Album-or-Favorite.md) | Ada/Sebagian (Linux `.deb`) | [`album_controller.dart`](../lib/features/playlist/controller/album_controller.dart) persists protected Default and file/folder/URI favorite entries, prevents duplicate favorites, saves/loads through `GetStorage`, and handles favorite removal and replacement order. [`edit_favorites_modal.dart`](../lib/features/playlist/views/edit_favorites_modal.dart) now stages file/folder/URL additions, delete, rename, Up/Down reorder, Add to playlist, Play, OK, and Cancel; Add file(s) exposes All supported/Video/Audio/Playlist/All file Linux filters, and Add URL exposes file/recent history, open-location, delete-selected, clear-all, store-only-entered, clipboard-paste, and process-subtitles preference. [`favorite_file_filter.dart`](../lib/features/playlist/helpers/favorite_file_filter.dart) maps Linux picker extensions; [`album.dart`](../lib/features/playlist/models/album.dart) persists the remote-subtitle favorite preference. [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart) handles remappable Alt+Insert and Ctrl+Insert. Exact Windows **This PC** native chrome is not reproduced; Linux uses the existing File/Album navigator. | Preserve existing album storage and selection. Keep favorite URL mode as add-only; Process subtitles persists as a play action for that favorite and remains mpv-only. Do not emulate Windows This PC chrome or add an external favorite-provider service. No apt package was added. | Sedang | P2 |
| Playback transport and Jump submenu | `Playback.pdf` pp. 1, 7–9 | Sebagian | [`controls_controller.dart`](../lib/features/playback/controller/controls_controller.dart) adds relative/absolute time jump actions, middle/before-end positions, and Linux/mpv-only frame-step. Linux keyframe navigation and the Scenes browser use local-file keyframe timestamps from `ffprobe`; navigation seeks through the active backend. Scenes now include chapters, bookmarks, subtitle cues, and keyframes. Subtitle cues can be loaded and repeated through the common seek path. Remote keyframe indexing, the PDF's exact shortcut matrix, and subtitle-position shortcut parity remain absent. | Keep keyframe indexing local-only and explicit on errors; do not claim frame-accurate or remote parity. `ffprobe` is provided by the existing `ffmpeg` apt dependency; no new apt dependency. Manually validate keyframe indexing and seeking with mpv/GStreamer/VLC, plus subtitle repeat on each backend. | Sedang–tinggi | P1 |
| Playback speed and audio time-stretch | `Playback.pdf` pp. 10–11, 66, 68 | Sebagian | [`playback_speed_controller.dart`](../lib/features/playback/controller/playback_speed_controller.dart) retains backend rate controls and optional rate persistence. mpv offers its existing pitch-preserving and pitch-shifting modes plus Rubber Band and FFmpeg `atempo`; GStreamer and VLC retain native rate behavior. | Preserve 1x startup and backend-specific behavior. Verify all four mpv algorithms at supported rates; no new direct apt dependency. `libmpv2` pulls in Rubber Band and FFmpeg/libavfilter through existing apt dependencies. | Sedang | P2 |
| Intro/outro and chapter skipping | `Playback.pdf` pp. 12–15 | Sebagian | [`video_and_controls_controller.dart`](../lib/features/playback/controller/video_and_controls_controller.dart) retains bounded intro/outro seeking and backend-native chapter navigation; custom intervals support forward skipping and an optional per-interval backward-seek toggle. A backward seek into an enabled interval lands 1 ms before its start; actual reverse-speed playback and chapter-title matching in Skip Setup remain absent (the separate title-skip option is mpv-only). | Verify interval boundaries, gaps, overlap validation, optional backward-seek behavior, and each active backend's seek behavior. Intervals are in seconds; no new apt dependency. | Sedang–tinggi | P2 |
| Playback repeat and shuffle modes | `Main.pdf` pp. 19–21; `Playback.pdf` pp. 1, 60–62, 66–72 | Sebagian | [`video_and_controls_controller.dart`](../lib/features/playback/controller/video_and_controls_controller.dart) applies repeat-current/repeat-playlist and opt-in random-next at completion; [`playback_repeat_policy.dart`](../lib/features/playback/controller/playback_repeat_policy.dart) and [`playback_shuffle_queue.dart`](../lib/features/playback/controller/playback_shuffle_queue.dart) implement the index policies. Playlist shuffle remains a separate listing-order action. Playback Settings' independent audio/video repeat and shuffle controls are absent; current repeat applies to the app's media-item/playlist flow. | Preserve existing end behavior when repeat is disabled and keep listing shuffle distinct from random-next. Do not claim independent audio-stream/video-stream repeat support where the player model exposes only media-item playback. | Sedang | P1 |
| Seamless playback and preload | `Playback.pdf` pp. 63–65 | Sebagian | Playback Settings supports opt-in best-effort next-item queueing for mpv and VLC plus same-pipeline `about-to-finish` transitions for GStreamer. VLC uses `libvlc_media_list_player`, applies saved seeks after startup, and reports active-item transitions to Dart; unsupported/live media falls back to ordinary completion/open. VLC's single-player queue does not guarantee gapless output. | Keep opt-in and backend-specific; verify multiple transitions, resume seeks, repeat/shuffle/end-of-playlist and manual next/stop. Do not promise PotPlayer's preload/combine modes or universal gapless output. No new apt dependency. | Tinggi | P2 |
| Bookmark editor and bookmark navigation | `Playback.pdf` pp. 2–6 | Sebagian | [`bookmark_controller.dart`](../lib/features/playback/controller/bookmark_controller.dart) and [`bookmark_editor_modal.dart`](../lib/features/playback/views/bookmark_editor_modal.dart) retain per-video storage and navigation, and provide current-file/current-playlist filters, search, list/grid thumbnails, batch time shifts, name/time edit, manual order, prompt-before-add, delete-after-jump, optional `.pbf` sidecar persistence, and an enabled-by-default toggle to list current bookmarks directly in the Playback menu. Listed items jump to their stored timestamps. Bookmark records use PotPlayer-compatible UTF-16LE/BOM, CRLF, millisecond positions and trailing index slots; `[PlayRepeat]` and other sections are preserved. Bookmark-type title presets remain absent. | Preserve app storage and A-B PBF sections; validate with real PotPlayer-exported bookmark files across Unicode names, duplicate times, and section preservation. No new direct apt dependency. | Sedang | P2 |
| Playback Settings seek and resume options | `Playback.pdf` pp. 1, 66–73 | Sebagian (Linux-portable options applied) | [`playback_settings_modal.dart`](../lib/features/settings/views/playback_settings_modal.dart) adds toggles for remembered video/audio positions, bookmark markers, seek thumbnail/time tooltip, mouse-drag pause, and mpv-only same-basename external-audio autoload; defaults preserve existing playback. Bookmark prompt/delete-after-jump and view/storage controls are also persisted. The Linux Preferences screen now offers pause on minimize/focus loss, last local media and last window size/maximized-state restoration, and desktop screen-saver inhibition. Independent audio/video repeat, window position restore, exact failure policies, and play-folder neighbors remain absent. Windows worker-thread, priority, and shell actions have no exact Linux equivalent. | Verify opt-in audio resume, default-preserving video resume, external track selection and settings persistence; do not map Windows-only process/shell behavior. No new runtime apt dependency. | Sedang | P2 |
| A-B and section-repeat controls | `Playback.pdf` pp. 57–59 | Sebagian | [`ab_loop_controller.dart`](../lib/features/playback/controller/ab_loop_controller.dart) retains marked sections with start, duration, repeat count, delay, title, persistence, and PBF import/export. [`playback_section_repeat_controller.dart`](../lib/features/playback/controller/playback_section_repeat_controller.dart) repeats current/previous/next subtitle cues from a selected local subtitle file and marked sections from the existing A-B list through shared playback position/seeking. Playback Settings now persist separate subtitle and marked-section loop count, delay, start/end shifts, end-delay toggle, and advance-to-next policy. A loop count of 0 means unlimited; finite counts include the initial play. General A-B retains its existing per-segment count/delay and point controls; no competing global A-B policy was added. | Preserve PBF/segment storage and existing A-B editor behavior. Section shifts clamp to the media duration and invalid/empty shifted ranges are rejected. Delay is applied only when enabled and another repeat/next section is scheduled. Validate all settings across mpv/GStreamer/VLC and confirm a finite repeat does not block ordinary playback after it completes. | Sedang–tinggi | P2 |
| Playback settings and Windows-only actions | `Playback.pdf` pp. 1, 66–73 | Sebagian | [`playback_settings_modal.dart`](../lib/features/settings/views/playback_settings_modal.dart), [`settings.dart`](../lib/features/settings/models/settings.dart), and the Linux Preferences hub expose persisted repeat/shuffle, intro/outro, seamless playback, hide-cursor, video/audio position retention, external audio, seek previews/tooltips, mouse-seek pause, pause-on-minimize/focus, screen-saver inhibition, and optional startup restoration. Window size/maximized state is restored; position is not, because Wayland controls placement. Independent audio/video stream repeat/shuffle and exact failure policies remain absent. Windows process priority, Registry/INI and Recycle Bin have no Linux equivalent. | Preserve defaults and settings ownership; do not duplicate window/seek settings. Keep the screen saver, startup media, tray, and global shortcuts opt-in; exclude Windows shell/process actions. | Sedang–tinggi | P2 |
| Playlist/Album content in Playback PDF | `Playback.pdf` pp. 16–56 | Sebagian | These pages show Album Settings, Playlist actions/settings, and custom playlist shortcuts. They overlap [`Album-or-Favorite.md`](inventory/Album-or-Favorite.md), the existing Album/Playlist code, and the Playlist gap row below; they are not new playback-controller features. | Do not duplicate Album/Playlist work. Handle remaining persistent ordering, custom shortcuts, and settings only in an explicitly approved Playlist stage; preserve read-only external lists and files. | Sedang | P2 |
| Playlist sorting, search, selection, and controls | `Main.pdf` pp. 50–67; `Playback.pdf` pp. 16–56; `Playlist.pdf` p. 1 | Sebagian | [`video_collection_sources.dart`](../lib/features/playlist/views/video_collection_sources.dart) exposes in-memory sorting for natural name, extension, loaded duration, local file size, local modified date, and random order; **Ctrl+1/2** set ascending/descending, and **Ctrl+4–9** select those supported criteria in playlist context. **Ctrl+3** (title metadata) and **Ctrl+0** (sort by folder) remain unavailable because their semantics are not implemented. Sort shortcuts are remappable; typing in text fields and shortcuts outside playlist context are left alone. Search filters the visible current listing case-insensitively by filename/display name or path, not embedded title tags. Selection supports multi-select, select all/invert visible, remove selected/unselected/all, duplicate cleanup, and unavailable-local-item cleanup; all affect only the in-memory listing, not files or album/external source data. Remappable **Del/Ctrl+Del/confirmed Alt+Del** act only in playlist selection mode; **Shift+Del** retains delete-current-and-skip. Remove unselected is a no-op without a current selection and keeps selected entries selected. Remove all requires confirmation and resets keyboard selection/navigation. Missing-item cleanup probes only absolute local paths, skips URIs/relative paths, removes only paths reported not found, and leaves items in place on filesystem errors; **Ctrl+T** invokes it. Duplicate detection uses exact location equality and retains the first occurrence. Directories remain first; unavailable duration/file metadata sorts last. [`playlist_sort.dart`](../lib/features/playlist/models/playlist_sort.dart) and [`playlist_filter.dart`](../lib/features/playlist/models/playlist_filter.dart) hold sort/filter policies; [`playlist_selection_test.dart`](../test/playlist_selection_test.dart) and [`open_shortcuts_test.dart`](../test/open_shortcuts_test.dart) cover selection and keyboard bindings. Existing item context actions include play, open location, copy path, properties, and confirmed delete from disk. Title-tag/release-date sorting, persistent custom queue ordering, other bulk add/edit/reorder/file-copy actions, and the full settings dialog remain absent. The PDF's “played” status has no separate per-item representation; resume-position records are not a reliable equivalent. | Keep album and external/remote read-only models. Before persistent remove/reorder shortcuts, distinguish scanned folder listings, read-only external lists, and mutable user queues. Removing a scanned entry must not persistently remove or delete its source file. | Sedang | P2 |
| Subtitle loading, visibility, and basic styling | `Main.pdf` pp. 3–10, 14, 17, 46–47; `Open.pdf` pp. 1, 74–80; [`Subtitles.pdf`](inventory/Subtitles.md) pp. 1–24, 84–96; `Tools.pdf` p. 6 | Sebagian | [`subtitle_controller.dart`](../lib/features/playback/controller/subtitle_controller.dart) loads local SRT/VTT/ASS/SSA through mpv, GStreamer, and VLC; remote URLs and combining remain mpv-only. The controller toggles/disables subtitles, cycles available tracks with remappable `Alt+L` (mpv: automatic → tracks → disabled; GStreamer/VLC: tracks → disabled), and copies the visible mpv cue to clipboard; native backends do not expose current cue text to Flutter. [`subtitle_settings_modal.dart`](../lib/features/settings/views/subtitle_settings_modal.dart) and [`subtitle_styling_controller.dart`](../lib/features/settings/controller/subtitle_styling_controller.dart) persist font, position, alignment, color, outline, bold/italic/underline/strikethrough, and letter spacing. Remappable `Alt+B` and `Alt+PageUp/PageDown` control bold and font size. Native GStreamer/VLC subtitle tracks may ignore Flutter styling. | Preserve existing defaults and backend limits. Do not imply GDI, DirectWrite, TV-OUT, VMR, or EVR parity. | Sedang | P1 |
| Subtitle tracks, priority, sync, encoding, and auto-load | `Subtitles.pdf` pp. 1, 25–32, 84–96, 97–123; `Playback.pdf` pp. 57–59; `Tools.pdf` p. 6 | Sebagian | Native external loading uses playbin `suburi` and `libvlc_media_player_add_slave`; track selection and delay remain through each backend. Sync menu now offers ±0.5/±5/±50 seconds (existing shortcuts remain ±0.5). mpv Loading settings persist `sub-auto`, `slang`, extra search folders, and `sub-codepage` (default `auto`). An opt-in debounced watcher still covers only manually loaded mpv files; automatically discovered subtitle files are not watched. | Retain mpv-only auto-load/codepage/folder/watch features and backend decoders' native encoding behavior. Track priority classes, second-track rendering, and automatically discovered-file watching remain unsupported. | Sedang–tinggi | P1 |
| Subtitle cue editor and save | `Subtitles.pdf` pp. 7–9, 97–123; `Tools.pdf` p. 6 | Sebagian | [`subtitle_editor_dialog.dart`](../lib/features/settings/views/subtitle_editor_dialog.dart) edits/adds/deletes and saves SRT/WebVTT/ASS/SSA cues; **Shift all cue times** takes a signed millisecond offset and atomically rejects negative starts or end-before-start. [`subtitle_browser_dialog.dart`](../lib/features/settings/views/subtitle_browser_dialog.dart) remains read-only and seeks/highlights selected/current cues. [`subtitle_document.dart`](../lib/utils/helpers/subtitle_document.dart) preserves timing syntax, cue IDs, ASS/SSA event fields and metadata. Multi-track browser, cue-to-current-playback sync, preview/edit integration and saving an embedded translated track remain unsupported. | Keep edits explicit and lossless; shift operations edit files and do not alter playback delay. | Sedang | P2 |
| OpenSubtitles search, account, and download | `Subtitles.pdf` pp. 33–45; `Tools.pdf` pp. 6–8 | Sebagian | [`open_subtitles_api.dart`](../lib/utils/helpers/open_subtitles_api.dart) supports title/language and opt-in local hash/size search plus authenticated downloads. Hash search sends only hash, size and language. Credentials remain in the Linux keyring. Other sites are manual browser destinations; uploader and provider integration remain absent. Official API documentation could not be accessed/verified, so no upload endpoint or automatic filename-search flow is guessed. | Do not upload media/subtitle or transmit filenames automatically. Keep API-key/account actions explicit; do not scrape third-party sites. Native backends can load downloaded local subtitle files. | Sedang | P2 |
| Online subtitle translation | `Subtitles.pdf` pp. 46–59; `Tools.pdf` p. 6 | Sebagian | [`subtitle_translation_api.dart`](../lib/utils/helpers/subtitle_translation_api.dart) supports Microsoft, DeepL, Google, LibreTranslate, LM Studio, Yandex and manual LibreTranslate-compatible endpoints. [`subtitle_translation_dialog.dart`](../lib/features/settings/views/subtitle_translation_dialog.dart) translates SRT/VTT/ASS/SSA file cues to a separate file. ASS override blocks and line-break escapes are protected; altered/reordered placeholders abort before saving. Translation remains opt-in; Papago API was discontinued in 2024. | Keep provider upload explicit and file-based; automatic translation/placement is not implemented. | Sedang | P2 |
| Audio-to-subtitle transcription, including real-time | `Subtitles.pdf` pp. 60–83 | Sebagian | [`subtitle_transcription_service.dart`](../lib/utils/helpers/subtitle_transcription_service.dart) extracts local audio with ffmpeg, parses `ffprobe` audio streams, invokes user-provided whisper.cpp/custom CLI, or sends audio to OpenAI Whisper only after explicit consent. File transcription offers automatic FFmpeg selection (default) or a selected audio stream; real-time chunking defaults to the first audio stream and accepts an explicit selected stream index. Models/executables remain user-supplied. | Keep resource-intensive VAD/voice-emphasis, automatic start conditions, engine/model downloads, and desktop loopback out until implementation/API/resource behavior can be verified. Preserve explicit consent for OpenAI upload. | Sedang | P2 |
| Windows subtitle output/rendering APIs | `Subtitles.pdf` pp. 1, 11, 84–91 | Tidak bisa di Linux (exact Windows APIs) | The Linux player uses Flutter UI/text and mpv/GStreamer/VLC video pipelines, not TV-OUT, VMR/EVR, GDI, or DirectWrite. Display connectors and modes are managed by the desktop environment/compositor. mpv hardware decoding is separately configurable on Linux. | Preserve those Linux-native paths and describe them as functional alternatives, not API parity. | Tinggi | P3 |
| Audio tracks and external audio | `Main.pdf` p. 2, 15; `Open.pdf` pp. 81–83; `Audio.pdf` pp. 1, 21–23 | Sebagian | [`audio_track_controller.dart`](../lib/features/playback/controller/audio_track_controller.dart) selects embedded tracks and loads external/local matching audio on mpv. The Audio menu includes track selection and audio-only recording. The Control Panel Audio tab provides Both/Left/Right/Swap channel modes on mpv; per-language/stream preference and 2nd-device audio remain absent. [`Audio.md`](inventory/Audio.md) records all 67 pages. | Keep track selection and external audio behavior unchanged. Do not claim per-language preference or a second output device. | Sedang | P2 |
| Audio equalizer, presets, output/channel and effects | `Main.pdf` pp. 15, 25–44; `Audio.pdf` pp. 1–67 | Sebagian | [`audio_equalizer_controller.dart`](../lib/features/playback/controller/audio_equalizer_controller.dart) and [`audio_equalizer_preset.dart`](../lib/features/playback/models/audio_equalizer_preset.dart) provide an opt-in persisted 10-band EQ and screenshot preset names for mpv, GStreamer, and VLC. [`audio_output_controller.dart`](../lib/features/playback/controller/audio_output_controller.dart) enumerates per-backend devices. [`linux_system_volume.dart`](../lib/utils/helpers/linux_system_volume.dart) uses `pactl`, preserves relative channel balance, and now backs the remappable `Ctrl+Alt+Shift+Up` system-volume increase (5% steps, capped at 100%). The Control Panel Audio tab also persists mpv-only channel mode, sync, left/right balance, layouts, sample rate, voice removal/emphasis, and independent pitch. The Audio menu can start/stop FFmpeg audio-only `.mka` recording. Remaining gaps include advanced per-channel volume, PCM bit-depth/output mode/pass-through, a second device, a dedicated recorder dialog, LFE/redirection and exact Windows/DLL decoder/muxer choices. | Preserve defaults and existing EQ/volume behavior. Keep backend-specific processing explicit; do not recreate DirectSound/WASAPI/DMO/MFT/DLL or Windows pass-through selectors. No new apt dependency is needed; the existing `.deb` already declares `pulseaudio-utils` and `ffmpeg`. | Tinggi | P2 |
| Filters menu, source/splitter and decoder management | `Filters.pdf` pp. 1–145; Main screenshot p. 2 | Sebagian | `menu_items.dart` has a root Filters menu with persisted custom mpv video/audio filter graphs, validation, clear actions, and independent persisted enable/disable toggles that retain the graph text. Existing saved filters remain enabled by default for backward compatibility. The 145-page reference is mainly DirectShow/DMO/MFT/D3D11/DXVA configuration and filter-priority selection; exact Linux parity is unavailable. Decoder/demuxer choice remains backend-owned; no codec enumeration/priority UI is present. Existing mpv hardware decoding, deinterlace, shader/effect stacks, audio EQ, VapourSynth and FFmpeg recording remain separate working alternatives. | Keep custom graphs separate for audio/video and mpv-only. Do not invent controls for backend-owned decoder/demuxer choice or load DirectShow, DMO, MFT, DLL or D3D11/DXVA components. | Tinggi | P2 |
| Video menu and color controls | `Main.pdf` pp. 11–13, 16, 45; `Video.pdf` pp. 1, 96 | Ada (P1 scope) | [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart) exposes Video controls, while [`video_processing_controller.dart`](../lib/features/playback/controller/video_processing_controller.dart) reuses persisted brightness/contrast/saturation/hue values, supports ±1 steps, and restores values after disabling controls. [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart) and [`keyboard_preferences_controller.dart`](../lib/features/settings/controller/keyboard_preferences_controller.dart) add remappable Q/W/E/R/T/Y/U/I/O actions while retaining modified shortcuts. Main.pdf also shows 360°/3D menus and the Control Panel Video tab. | Preserve current color actions and settings. Remaining Video features are tracked separately; do not recreate the Control Panel sliders. | Rendah–sedang | P1 |
| Pixel shaders and color/HDR processing | `Video.pdf` pp. 3–21 | Sebagian (GPU/desktop validation pending) | GStreamer retains its independent pre-resize GLSL presets/custom shader and ordered stack, and has a separate persisted post-resize stack of up to 16 user fragments, placed after `videoscale` and the resize capsfilter; the new stack is empty by default. mpv retains manual ICC selection and metadata-based opt-in HDR-to-SDR. It now also offers a 50–300-nit SDR nominal peak (100 default), opt-in HDR10+ ST 2094-40 via libplacebo, and opt-in YCgCo conversion. YCgCo uses source metadata and refuses unsupported/missing values. Automatic display-profile discovery remains absent. ICC depends on Little CMS in the selected mpv renderer; HDR10+ needs a functional libplacebo GPU device and could not be runtime-tested in the headless environment. | Keep shader/render APIs distinct from CPU filters. Validate GLSL compilation/order and visual output on X11/Wayland. HDR10+ GPU initialization and color output need a desktop/GPU test; YCgCo must not guess missing metadata. Keep ICC selection manual and do not claim Direct3D or exact PotPlayer color parity. Existing `.deb` dependencies include `gstreamer1.0-gl` and `libmpv2`; no new apt dependency was added. | Tinggi | P3 |
| 3D/stereoscopic and 360° video | `Main.pdf` pp. 11–14; `Video.pdf` pp. 22–35, 95 | Sebagian | GStreamer offers SBS/TAB single-eye extraction to 2D. mpv uses FFmpeg `stereo3d` for 2D selected-eye, full SBS/TAB, red/cyan anaglyph (Dubois, gray, half-color, and color), green/magenta and yellow/blue anaglyph variants, red/green gray anaglyph, and row/column/checkerboard interleaving. mpv also offers a persisted **Swap left/right eyes** toggle for tagged or manually selected SBS/TAB input; it reverses the eye-order tag before applying the selected output. A one-shot **Detect and select input layout (mpv)** action reads `video-params/stereo-in`; it accepts explicit `sbs2l`/`sbs2r` and `ab2l`/`ab2r` tags, preserves right-first eye order in the filter, and saves the detected layout like a manual choice. Untagged or unsupported formats are not guessed or applied. mpv `v360` supports flat projection, yaw/pitch and pointer-drag. Optional 360 auto-detection still uses conservative high-resolution aspect-ratio heuristics for equirectangular, 3×2 cubemap and 6×1 cubemap; the available `VideoParams` has no 360 projection metadata field, so dual-fisheye/EAC remain manual. No shutter-glasses/MVC/3D Vision path or stereo subtitle depth. Main.pdf shows corresponding 360°, stereo-output, and stereo-subtitle menus. | Use only explicit mpv stereo metadata for input-layout selection; unknown metadata must not change the current choice. Preserve manual layout and projection selection. The 360 heuristic can misclassify panoramas, so keep it opt-in. Validate eye swap and output on actual stereo samples; validate anaglyph with matching glasses and interleaving with a compatible display. Filter-graph/CLI tests are not visual proof. | Tinggi | P3 |
| Resize, crop/extend, margins, rotation and deinterlacing | `Video.pdf` pp. 36–63; `Aspect Ratio.pdf` p. 1; `Window Size.pdf` p. 1 | Sebagian (native resize implemented; visual validation pending) | Video > Geometry is available on mpv and GStreamer. mpv uses FFmpeg/libavfilter for rotation/flip, aspect crop presets (original, 4:3, 16:9, 21:9, square), arbitrary left/right/top/bottom pixel margins (0–4096 each), a bottom-margin crop from 0% to 30% in 5% steps, and BWDIF deinterlacing. The existing binary deinterlace toggle now has a remappable `Ctrl+I` shortcut on mpv and GStreamer; PotPlayer's Auto mode, field-order controls and software/hardware method choices remain unavailable. GStreamer uses `videoflip`, `aspectratiocrop`, `videocrop`, `videoscale`, and its `deinterlace` element; resize caps are placed after geometry and preserve display aspect ratio. GStreamer and VLC now provide the same opt-in Never/Smaller/Larger/Always resize conditions and editable 1280×720 target (16–8192 per dimension); VLC chooses output callback dimensions and applies changed settings after the next media open. These controls resize decoded output, not decoder/hardware target size. The selectable FFmpeg methods (Fast Bilinear/Bilinear/Bicubic/Gauss/Lanczos/Spline) remain mpv-only. GStreamer uses the videoscale default; VLC uses its existing video callback scaler. The default condition is Never on all backends. A GStreamer smoke pipeline verified 720×576 input with 16:15 pixel aspect ratio scales to 960×720 with 1:1 pixel aspect ratio; visual playback is still unverified. The percentage is calculated from active video dimensions, including selected stereo-eye area. On mpv, **Subtitle only (no video crop)** applies the selected bottom-margin percentage to mpv subtitle and live-caption padding instead of cropping the frame; GStreamer and VLC do not expose this mode. An mpv-only **Pan & Scan** dialog persists video-zoom and horizontal/vertical pan values for the displayed viewport; it does not independently move a stereo eye, create HDMI frame-packing, decode MVC, or change source dimensions. Video > Texture Scaling Quality separately controls Flutter output interpolation (backend default, nearest, low, medium, high) for mpv and native texture presentation. It does not choose decoder-side target resolution or resizer quality. SBS/TAB eye cropping remains GStreamer-specific. Window sizing stays separate. Frame Size screen margins are separate presentation padding, not this source-frame pixel crop. | Keep video cropping independent of window sizing. Distinguish decoded output scaling, Flutter presentation transforms, margins, and interpolation; preserve existing defaults and gate resizer-method choices to mpv. | Sebagian | P2 |
| Frame Size presets, transforms, margins and shortcuts | Seven `PotPlayer/Frame Size/` screenshots, pp. 2–7 (inventory: [`Frame-Size.md`](inventory/Frame-Size.md)) | Ada sebagian; Linux Flutter texture presentation; active external GStreamer sink cannot scale/move | [`frame_size_controller.dart`](../lib/features/playback/controller/frame_size_controller.dart) provides actual-size/position reset, zoom, independent axis stretch/compress, movement, preset cycling, and up to 50 custom presets (add, rename, update, delete, reorder). Built-ins include Default, Zoom 1–3, Increasing width 1–3, and Increasing height 1–3; the captured Increasing width 2 size is 1.4×1, while the screenshot's Position 1,1 is not copied to the Linux centered-offset model. Four 0–30% screen margins are presentation padding, can be limited to fullscreen, and have an independent remember toggle. Size/position and margins are not remembered by default. [`video_screen.dart`](../lib/features/playback/views/video_screen.dart) applies the transform after decoding to mpv/GStreamer Flutter textures and VLC texture output. The existing Video > Resize, Video > Geometry crop, and mpv Pan & Scan are unchanged and remain distinct. An active GStreamer external sink refuses scaling/positioning with a warning; frame margins are applied through its output rectangle. The screenshot's numpad actions use the existing remappable keyboard settings, initialized to the captured keys. No apt dependency was added. | Keep transforms presentation-only and bounded (scale 0.5–3, position -1–1); don't alter decoded dimensions, source crop, or window size. Validate texture and external-sink behavior visually on X11/Wayland and test remapping; do not describe the built-in choices as PotPlayer factory defaults. | Sedang | P2 |
| Video effects and deinterlacing filters | `Video.pdf` pp. 44–54, 60–62; `Filters.pdf` p. 1 | Sebagian | GStreamer supports deinterlacing, gamma, and Gaussian blur/sharpen. mpv/libavfilter offers BWDIF, grayscale, invert, sharpen, denoise, deblock, deband, soften, smoothed auto-levels, and optional HDR-to-SDR. Video > Software effect stack (mpv) persists a user-ordered combination, adds FFmpeg CAS as an explicitly labeled sharpening alternative (not WarpSharp), and provides opt-in `minterpolate` at 2× `container-fps` (valid source rates up to 60 fps; variable-rate results are approximate). A persisted 0–200% (default 100%) global strength scales sharpen/CAS, denoise, deblock, deband, and soften; other effects retain prior behavior. Stack and legacy single-effect settings are migrated; CPU filters remain mpv-only. Exact WarpSharp, luma/chroma offsets, denoise variants, and full parity remain absent. VapourSynth is tracked separately. | Keep CPU filtering independent of presentation APIs. Validate filters against the installed runtime; keep interpolation opt-in, report unsupported rates, and do not describe CAS as WarpSharp. | Sedang–tinggi | P2 |
| Source-frame capture and thumbnail generation | `Video.pdf` pp. 64–73; `Tools.pdf` pp. 1–15; `Open.pdf` pp. 1, 33–51 | Sebagian | Tools offers single-frame save and copy-to-clipboard, plus a persisted sequence count (1–30, default 5). Sequence timing supports the existing 100–5000 ms mode (default 700) and an mpv-only paused `frame-step` interval (1–300 frames, default 30); GStreamer/VLC retain time-based capture. Filename templates accept `{date}`, `{time}`, `{media}`, and `{index}`; the empty default preserves existing timestamped names. Formats remain PNG/JPEG/BMP/WebP (default PNG; JPEG quality 100; WebP uses existing FFmpeg). The six-frame thumbnail sheet has configurable output width (320–4096, default 1472), columns (1–6, default 3), margin (0–64, default 8), timestamp labels (on by default), optional media filename, label font size (8–32 px, default 14), bold labels, and a generic Rein Player mark; new overlays default off and preserve the previous 1472×624 sheet. Capture uses mpv screenshots or native GStreamer/VLC frames; Linux clipboard export uses GTK/GDK. Desktop portal capture remains a distinct screen-capture path and does not reproduce PotPlayer's DXGI/DirectDraw/game-capture settings. | Keep source-frame capture separate from desktop capture. Test frame stepping on mpv and millisecond timing on all backends; confirm template sanitation does not overwrite existing custom-name outputs, and inspect sheet aspect/layout at boundary settings. Verify each image format and clipboard interoperability before claiming full parity. | Sedang | P1 |
| Video recording | `Video.pdf` pp. 74–86 | Sebagian (mpv stream + FFmpeg source record; size split evaluated, not safely supported) | mpv keeps its existing `stream-record` Matroska path by default. Video > Recording exposes codec and hourly segment choices on mpv as well as GStreamer/VLC. On mpv, choosing a non-default codec or hourly split opts into FFmpeg source recording; GStreamer/VLC already use that path. The available video choices are source stream-copy (default), MPEG-4 Part 2 at 2000 kb/s, or H.264 via libx264 at CRF 23; audio is copied. An opt-in **Record audio only** mode uses FFmpeg source recording on all backends, writes the first audio stream to `.mka` without transcoding, and excludes video, filters, subtitles, and overlays. Audio stream-copy preserves the source codec without an encoder load, and audio-only output has no A/V synchronization requirement. FFmpeg source recording supports optional hourly numbered Matroska segments; video stream-copy boundaries wait for source keyframes, while re-encoded streams request hourly keyframes. Device/disc inputs are rejected. Network sources start where the server stream allows. The FFmpeg segment muxer exposes time/frame split points, not a byte-size boundary. A synthetic HLS test with `hls_segment_size=30000` and two-second segments produced 517,564–576,220-byte files (about 17–19× the requested size), so the HLS option cannot guarantee a hard file-size cap. A rendered-output recorder is also absent: desktop capture would include unrelated windows/controls and there is no shared frame/audio tap across mpv, GStreamer, and VLC. | Keep source recording distinct from rendered capture; do not silently fall back when an encoder is unavailable. Do not market HLS size targets as hard per-file caps. Preserve mpv's default `stream-record` path when codec is stream-copy and splitting is off; explicitly warn that FFmpeg source recording reopens the input and excludes player processing. | Sedang–tinggi | P2 |
| AviSynth/VapourSynth script integration | `Video.pdf` pp. 87–94 | Sebagian (mpv) | Video > Video Processing (mpv) can load a user-selected `.vpy` script through mpv's optional `vapoursynth` filter. Script paths are persisted; the UI warns that the script executes Python with the user's permissions, and filter/runtime failures are reported. This uses mpv's streaming bridge, not full VapourSynth random-frame access; GStreamer/VLC do not use it. | Keep script selection opt-in and mpv-only. Scripts must consume mpv's `video_in` and pass through duration frame properties. Report missing mpv build support/runtime. Scripts needing arbitrary frame access should use `vspipe` outside this player path; do not add an unavailable runtime as a mandatory `.deb` dependency. | Tinggi | P3 |
| Windows renderer/output settings | `Video.pdf` pp. 2, 97–104 | GStreamer Linux sinks implemented; Windows API parity tidak bisa di Linux | Video > GStreamer video output exposes the default Flutter texture, `glimagesink`, and `vulkansink`. The native plugin attaches the selected GstVideoOverlay to the Flutter view and updates its render rectangle from Flutter layout. `gstreamer1.0-gl` supplies GL sink support; existing `gstreamer1.0-plugins-bad` supplies the Vulkan sink. VMR/EVR, Direct3D and Windows exclusive-output APIs do not map directly. | Keep filtering, rendering API and presentation sink separate. Retain the current Flutter texture as default; report missing plugins, unsupported display handles, and GPU/driver initialization failures explicitly. Visually validate overlays and controls on X11 and Wayland before treating both direct sinks as production-ready. | Tinggi | P3 |
| Resolution and high-resolution playback | `Video.pdf` pp. 97–104 | Sebagian | No explicit application resolution cap is present. Linux mpv offers opt-in **Auto-safe hardware decoding**, configured at startup and off by default; it keeps mpv's safe software fallback and requires compatible system GPU drivers. GStreamer/VLC frames are copied through [`rein_player_backend_plugin.cc`](../linux/rein_player_backend_plugin.cc). No universal driver/runtime package is added. | Test only on supported GPU/codec combinations; retain software decoding as default and fallback. Do not promise 4K/8K real-time playback or expose the mpv setting for other backends. | Tinggi | P1 |
| Aspect ratio presentation, frame size and window sizing | `Main.pdf` p. 2; `Video.pdf` pp. 37–43, 55–59; `Aspect Ratio/` pp. 1–13; `Frame Size/` pp. 2–7; `Window Size/` pp. 1–4 | Sebagian; Aspect Ratio mpv, Frame Size presentation, and explicit Linux window-size controls implemented | Linux Aspect Ratio supports Keep AR (default), Stretch by Keeping AR, Stretch, 0.5×/1×/1.5×/2× viewport modes; display-area/source-DAR/fixed/custom ratio overrides; custom dimensions 1–10000; and remappable Ctrl+F5/Ctrl+F6. GStreamer/VLC show an mpv-required notice. Existing fullscreen Keep AR/Stretch takes precedence. Frame Size remains a distinct viewport transform. Window Size provides 0.5×–2× video-output sizing, configurable 30/45/60/75%-default desktop width presets, custom size 420–8192, video-aspect-fit, bounded maximize/minimize, nudges and placement; values persist and Alt+1–4 / Ctrl+Alt+Numpad shortcuts are remappable. Window Size Control only edits preset percentages. Playback-start thresholds, exact Windows maximize modes, and another-display selection are not implemented; Linux compositor placement behavior varies. Aspect Ratio crop, Frame Size transform, decoded output scaling, and actual window geometry remain separate. No apt dependency was added; `screen_retriever` was already transitive and is now directly declared. | Preserve source crop, Frame Size transform, decoded output scaling, presentation aspect override, and window size as distinct settings. Test varying video aspect ratios and geometry requests on X11 and Wayland; report compositor limitations. | Sedang | P2 |
| Filters and decoder selection | Main screenshot p. 2; `Filters.pdf` p. 1; `Video.pdf` pp. 2–21, 36, 44–54, 60–62, 97–104 | Sebagian | Root Filters menu and bounded custom mpv video/audio filter inputs are implemented in `menu_items.dart`; `VideoPlayer` wraps mpv properties and hardware decoding can be opted into as `auto-safe` from Video. Generic filter/decoder enumeration and source/splitter priority controls are absent because codecs/demuxers are backend-owned. See Video rows for geometry, effects, shader, and VapourSynth limits. | Preserve the implemented menu and expose only properties supported by the selected backend; retain software decoding by default. Exact DirectShow/Windows filter components are **tidak bisa di Linux**. | Tinggi | P2 |
| Skins, UI behavior and miscellaneous playback options | `Main.pdf` p. 2; `Skins.pdf` pp. 1–10, 11–42; `Misc.pdf` pp. 1–28 | Sebagian (Linux idle logo, stay-on-top, settings presets, and supported auto-rules implemented) | [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart) adds Linux **Skins > Set Idle Logo**, **Clear Idle Logo**, and **Idle Logo Position**, plus **Misc > Stay on top** and **Configuration Management**. A local PNG/JPEG/WebP (max 16 MiB) can be shown when no media is loaded, positioned Center/Tile/Stretch/Fit; path and position persist, with no custom logo by default. [`no_media_placeholder.dart`](../lib/features/playback/views/no_media_placeholder.dart) retains the original ReinPlayer placeholder and shows a load error for a missing/invalid saved image. Stay-on-top modes Never/When media is open/Always/While playing persist, default to Never, and preserve manual pin/fullscreen behavior. Configuration Management supports CRUD/reorder, activation, updating, and versioned JSON import/export of one preset at a time; automatic conditions include filename/album text, duration/dimensions/FPS/aspect ratio, exact FourCC, and AC/battery state when Linux sysfs exposes it. Local path/device values are excluded from portable settings. Metadata rules need local files and existing `ffmpeg`/`ffprobe`; network/live sources may only match filename/power conditions. Some controller-cached settings require restart. Whole-collection transfer, return-to-previous-preset, PotPlayer `.dsf`/XML import, startup/random logos, HSB/RGB palette, OSC, window zoom, touch, menu style, and general configuration options remain gaps or Windows-specific. No apt dependency was added. | Keep UI Flutter-native and only expose Linux-supported preferences. Do not load arbitrary `.dsf`/XML bundles or claim full skin parity. | Sedang–tinggi | P3 |
| Tools: Browser window and navigator tabs | `Main.pdf` p. 2; `Tools.pdf` pp. 1–12; `Navigate.pdf` p. 1 | Sebagian (Linux Scenes adaptation implemented) | [`tools_controller.dart`](../lib/features/tools/controller/tools_controller.dart) opens HTTP(S) pages in an application-owned GTK/WebKitGTK browser window on Linux; the native window supports tabs, address entry, back/forward, and reload. F9 remains remappable. [`navigator_dialog.dart`](../lib/features/player_frame/views/navigator_dialog.dart) provides File/Album/URL/Menu navigation, chapter/bookmark sections, and Tools > Scenes: chapters in Time, saved bookmarks in Markers, and user-selected local subtitle cues in Subtitles; selecting a scene seeks playback. Subtitle cues use the existing SRT/VTT/ASS/SSA parser. OpenSubtitles search remains under Subtitles, not as a Browser tab. The PDF's empty online-subtitle and Scenes panes do not define a provider or detection behavior. | Preserve the current Browser and Navigator. Do not duplicate existing menu/subtitle tools or add automatic scene detection/online providers without a defined source. No new dependency is required. | Sedang–tinggi | P2 |
| Tools: screen capture and PIP options | `Main.pdf` p. 2; `Tools.pdf` pp. 1–2, 12–15 | Sebagian (Linux live PIP, broadcast split, and cursor mode implemented) | [`tools_controller.dart`](../lib/features/tools/controller/tools_controller.dart) provides portal-based full-screen/rectangular PNG capture, screenshot-preview region selection, persisted area coordinates, and two-region PIP PNG composition. [`screen_capture_settings_modal.dart`](../lib/features/settings/views/screen_capture_settings_modal.dart) persists area/PIP settings; Ctrl+Alt+F1/F2 select regions, Ctrl+Alt+F3/F4 choose the PIP primary region, and **Capture PIP Screenshot** creates the composition. Separately, Tools > Open Live PIP Capture uses the ScreenCast portal and GStreamer compositor to show a live two-region composition in the player viewport; it is not a persistent desktop capture window. Linux live capture exposes persisted cursor visibility and broadcast split controls, defaulting cursor visibility on and split off. Still screenshot capture is unchanged. The app also offers Linux live-screen FPS and Gaussian smoothing controls. Persistent always-on-top capture windows, translucency controls, and Windows H/W/Daum filters have no claimed cross-compositor equivalent. | Preserve still screenshots and current capture settings. Keep live PIP separate from still capture and normal one-source live capture; validate portal permissions, monitor bounds, cursor visibility in both states, split composition, and PIP composition on supported X11/Wayland desktops before claiming support. Do not claim exact parity for Windows-only filters or global capture-window behavior. | Sedang–tinggi | P2 |
| Control Panel | `Main.pdf` p. 2, pp. 15–18, 25–48; `Tools.pdf` p. 1 | Sebagian (tahap implementasi Linux lanjutan) | [`control_panel_modal.dart`](../lib/features/settings/views/control_panel_modal.dart) menyediakan Audio, Video, Subtitle, dan Playback. Tab Audio memakai EQ/preset, output/system volume, dan audio processing yang ada. Tab Video memakai brightness/contrast/saturation/hue. Tab Subtitle menambah track, sync, dan penempatan Up/Down/Left/Right memakai controller styling yang sudah ada, plus link ke font/settings. Tab Playback menambah seek, ±speed, reset 1x, dan A-B segment. F7 tetap remappable. Lihat [`Control-Panel.md`](inventory/Control-Panel.md). | Pertahankan batas backend dan state controller yang ada; Windows DirectShow/WASAPI/DMO/MFT/second device dan pass-through exact tidak dibuat ulang. | Sedang | P1 |
| Preferences, shortcuts and dialogs | `Main.pdf` p. 2; `Preferences.pdf` pp. 1–742 | Sebagian; Linux-capable subset implemented; 355 tests, static analysis, Linux release build, and `.deb` package build checked; desktop GUI validation remains pending | [`preferences_dialog.dart`](../lib/features/settings/views/preferences_dialog.dart) exposes General, Keyboard, Playback, Subtitles, Video, Audio, Window, Locations, Linux Devices, and Advanced sections. Existing feature settings remain in their owning dialogs. New Linux options cover update notices, Material theme mode (custom player surfaces remain dark), startup media/window state, pause policies, screen-saver inhibition, MPRIS, StatusNotifier tray integration, portal global media shortcuts, mouse/touch actions, and direct links for existing Linux video/audio controls. F5 opens the hub; Ctrl+F5 remains Aspect Ratio. PotPlayer Windows APIs, unsafe extension scripts, window-position restore, and unsupported backend controls are not claimed. Static analysis reports 115 informational deprecation notices and no warnings/errors. The built `.deb` has no new runtime apt dependencies; `libx11-dev` and `libxi-dev` are build-only. | Keep Windows APIs and provider-specific automation out. Manually verify defaults/persistence, portal denial and approval, no-tray-host behavior, tray close/quit semantics, screen-saver behavior, window restoration, theme, and backend capability gating on X11/Wayland. | Tinggi | P2 |
| Playback/system information | `Main.pdf` p. 2; `System Info.pdf` (55 pages) | Sebagian (Linux `.deb`) | [`playback_system_info_dialog.dart`](../lib/features/settings/views/playback_system_info_dialog.dart) reports backend, playback state/position, local ffprobe container/stream metadata, OS/app/Dart data, Linux `/proc` processor/memory totals, refresh, and copy-summary. Remote/live/non-file sources are honestly unavailable. [`linux_system_info.dart`](../lib/utils/helpers/linux_system_info.dart) parses bounded ffprobe JSON. Validasi: 359 test serial, analisis tanpa warning/error, Linux release dan `.deb` lulus. | Keep Windows Direct3D/process/memory categories and registry/process details out. Manual-test local files, missing ffprobe, remote URLs, copy/refresh, and `/proc` restrictions. No new apt package. | Sedang | P3 |
| PotPlayer-specific Windows decoders and graphics APIs | `Video.pdf`, `Filters.pdf`, `System Info.pdf` (family screenshots; verify the exact page in the relevant PDF before implementation) | Tidak bisa di Linux (exact Windows APIs) | The Linux target is Flutter desktop with mpv/GStreamer/VLC package dependencies, not DirectShow/Direct3D. | Where feasible, offer an mpv/libav equivalent; do not add a Windows-only dependency or represent it as identical functionality. | Tinggi | P3 |

## TAHAP Album/Favorites — implementasi selesai

Analisis dan implementasi tahap **Album/Favorites** selesai. Menu, editor,
multi-file/filter picker, favorite folder, URL history, urutan, staging,
persistensi, dan pintasan sudah ada di kode Linux.

| Cakupan | Hasil implementasi | Batasan Linux/.deb |
|---|---|---|
| Menu dan shortcut | Default tetap dilindungi; Add Current Item/Folder dan Edit Favorites tersedia. Alt+Insert/Ctrl+Insert remappable dan memerlukan item/folder lokal yang sesuai. | `This PC` dipetakan ke Navigator File/Album; tidak meniru dialog Windows. |
| Add file(s) | `FavoriteFileFilter` menyediakan All supported, Video, Audio, Playlist, dan All files; pemilihan banyak file serta pencegahan duplikat lokasi diterapkan. | Pilihan filter tampil sebelum picker GTK/KDE; chrome native tidak disalin. All files memang tidak membatasi ekstensi. |
| Add folder | `getDirectoryPath()` menambahkan folder sebagai favorite dengan basename sebagai judul. | Tidak melakukan pemindaian folder otomatis saat menambahkan favorite. |
| Add URL | File/Recent URL, open file location, delete/clear history, clipboard paste, pengaturan riwayat, dan opsi Process subtitles disediakan. URL menjadi favorite saja; proses subtitle tersimpan sebagai aksi mpv-only. | Tidak menyimpan credential URL; Process subtitles tidak mengubah pemutaran URL biasa. |
| Editor dan persistensi | Add/Delete/Edit/Up/Down/Play/Add to playlist/OK/Cancel bekerja dengan staged favorite data; model dan urutan disimpan menggunakan struktur album yang ada. | Add to playlist adalah aksi terpisah dan tidak dibatalkan oleh Cancel pada editor. |

**Dependensi apt:** tidak ada paket baru yang diharapkan untuk tahap ini.
`file_picker` sudah menjadi pustaka Flutter repo dan menyediakan dialog native
Linux, sedangkan `url_launcher` sudah dipakai untuk open-file-location. Paket
`.deb` tidak memerlukan perubahan dependency untuk fitur ini.

**Konflik yang harus dicegah:**

- Jangan mengubah album/playlist/sort yang sudah berfungsi.
- Jangan menyatukan fungsi favorit dengan remote album atau external playlist.
- Jangan menggandakan komponen URL; gunakan Open URL/history yang sudah ada.
- Jangan mengubah shortcut atau modifier Alt/Ctrl/Insert yang sudah teruji.
- Jangan mengklaim equivalence exact dengan `This PC` atau native Windows.

**Verifikasi implementasi:** format dan analisis statis telah dijalankan;
test terarah Album/Favorites, shortcut, dan Open options lulus. Linux release
build dan `.deb` build juga lulus. Manual Debian/Ubuntu X11/Wayland masih perlu
memvalidasi picker, URL history, proses subtitle, OK/Cancel, dan playback
favorites.
Verifikasi build saat ini: `flutter build linux --release --no-pub` berhasil
dan `./dist/build.sh deb` menghasilkan
`build/reinplayer_1.1.0_linux_amd64.deb` (13 MB) dengan ABI WebKitGTK 4.1.
Tidak ada dependency apt baru untuk tahap Album/Favorites.

## Debian package and dependencies

The `.deb` build is implemented by `dist/build.sh deb`: it expects a completed
Flutter Linux release bundle under `build/linux/x64/release/bundle`, stages it,
normalizes staged directory/file permissions for Debian, and invokes
`dpkg-deb --build`. CI's Linux job runs `flutter build linux --release` before
that script.

`dist/deb/DEBIAN/control` currently declares these apt runtime packages:
`libgtk-3-0`, `libmpv2`, `libgstreamer1.0-0`,
`libgstreamer-plugins-base1.0-0`, `gstreamer1.0-plugins-base`,
`gstreamer1.0-plugins-good`, `gstreamer1.0-plugins-bad`,
`gstreamer1.0-gl`, `gstreamer1.0-plugins-ugly`, `gstreamer1.0-libav`,
`gstreamer1.0-alsa`, `gstreamer1.0-pulseaudio`, `libvlc5`, `vlc`,
`xdg-user-dirs`, `xdg-desktop-portal`, `xdg-desktop-portal-gtk`, `curl`,
`libsecret-tools`, `libdvdnav4`, `libbluray2`, `v4l-utils`, `dvb-tools`,
`rclone`, and `udisks2`.
Live Screen Capture uses the already declared runtime apt package
`gstreamer1.0-pipewire`,
which supplies GStreamer's PipeWire source plugin and pulls in PipeWire
runtime packages transitively. The checked Ubuntu 22.04 archive uses
`libpipewire-0.3-0`; Ubuntu 24.04 Noble resolves this as
`libpipewire-0.3-0t64`. The app does not link PipeWire APIs directly, so
neither runtime package is a separate direct dependency and
`libpipewire-0.3-dev` is not needed.
Live PIP reuses that PipeWire source plus the already declared
`gstreamer1.0-plugins-base` compositor and `gstreamer1.0-plugins-good` crop
plugins; it introduces no new runtime apt dependency.
Optional V4L2 audio preview uses GStreamer device providers and an audio source
in the paired capture pipeline. `gstreamer1.0-alsa` supplies ALSA capture and
`gstreamer1.0-pulseaudio` supplies PulseAudio capture; the existing
`gstreamer1.0-pipewire` provides PipeWire capture. These are runtime plugin
packages, not C++ link-time dependencies.
Native compilation also includes `gio-unix-2.0` for portal-provided file
descriptors, provided by the build package `libglib2.0-dev`.
The video-processing additions require no new apt packages:
`gstreamer1.0-plugins-bad` provides `gaussianblur`,
`gstreamer1.0-plugins-good` provides `videocrop`, and the existing `ffmpeg`
and `libmpv2` packages provide the libavfilter runtime used for 360° projection,
software effects, and tone mapping.
The in-app Linux browser additionally requires the runtime package
`libwebkit2gtk-4.1-0`. When building against WebKitGTK ABI 4.0 instead, the
Debian package staging step substitutes `libwebkit2gtk-4.0-37` and labels the
artifact with `_webkit4.0`; CMake selects ABI 4.1 when available and falls back
to 4.0.
`v4l-utils` provides `v4l2-ctl` for V4L2 device controls; `dvb-tools` provides
`dvbv5-scan` and DVB scan tables. The Flutter package `path_provider`
(`^2.1.5`) stores scan results in the app support directory; it is resolved
through `flutter pub get` and has no separate apt package. The `rclone` apt
package supports configured remotes and the direct S3-compatible connection
form; S3 secret keys are passed to rclone in the child process environment.
The `udisks2` package provides `udisksctl` for mounting selected ISO images
read-only as loop devices.

The restored remote playlist/WebDAV implementation uses the `curl` executable
and `secret-tool`; these are supplied by the apt packages `curl` and
`libsecret-tools`, respectively. The Dart `xml` package (`xml: ^6.5.0`) parses
WebDAV responses; it is fetched by `flutter pub get` and has no separate apt
package. `curl` and `libsecret-tools` are available in the configured
Debian/Ubuntu apt repositories.

## Validation and packaging notes

1. `test/widget_test.dart` initializes MediaKit and the shared VideoPlayer
   before mounting the app. In the transcription follow-up, all 74 tests in
   `flutter test` passed; targeted `flutter analyze` found no issues, and
   `dart format --set-exit-if-changed` passed. Flutter 3.35.1 also completed
   `flutter build linux --release` and `./dist/build.sh deb`; the generated
   package metadata contains the existing `ffmpeg` apt dependency. A full
   repository-wide `flutter analyze` was not run.
2. The Open follow-up focused tests pass for settings serialization, subtitle
   cue merging, Linux media URI selection, shortcuts, playlist parsing, native
   backends, remote connections, and language coverage. Targeted analysis
   reports no errors or warnings; the existing keyboard modal deprecation info
   was fixed as part of the touched UI.
3. `flutter build linux --release` and `dist/build.sh deb` succeeded after the
   Open follow-up. Package metadata includes `libdvdnav4` and `libbluray2`;
   `libdvdread` is installed transitively by `libdvdnav4`.
4. `dist/build.sh deb` removes `build/deb_package`, strips libraries in the
   release bundle, and edits the source control file's version in place.
   Preserve and restore `dist/deb/DEBIAN/control` when validating a package,
   and do not overwrite unrelated user changes.
5. In this Open continuation, all 11 targeted DVB/V4L2/Open tests passed,
   targeted Dart analysis reported no issues, `flutter build linux --release`
   succeeded, and `./dist/build.sh deb` produced a Debian package whose
   metadata includes `v4l-utils`, `dvb-tools`, and `rclone`. Physical DVB,
   tuner, DVD, and Blu-ray hardware was not available for runtime validation.
6. S3/rclone/IPTV validation: all 10 focused tests passed, `dart analyze`
   completed without errors (existing informational lint notices remain in
   the remote form), the Linux release and `.deb` builds succeeded, and the
   package metadata includes `rclone`. Live S3, rclone, Xtream, and IPTV
   provider services were not available for integration testing.
7. DVD/Blu-ray ISO support: focused structure-validation tests and targeted
   Dart analysis passed; Linux release and `.deb` builds include the new
   `udisks2` dependency. VLC uses direct DVD/Blu-ray ISO source URIs; direct
   playback still requires manual validation with real images. Physical `.iso`
   playback and desktop polkit mounting for other backends need validation on
   a Debian/Ubuntu desktop.
8. Stereo-output follow-up: all 33 playback settings tests passed, Flutter
   analysis reported no issues, and FFmpeg smoke checks accepted all 16
   retained/added `stereo3d` output formats. The Linux release and `.deb`
   package builds succeeded. Visual output still needs manual testing with
   matching anaglyph glasses or a compatible interleaving display; no new apt
   dependency was added.
9. Stereo eye-swap follow-up: mpv adds a persisted eye-order toggle for SBS/TAB
   sources. All 33 playback settings tests passed, Flutter analysis reported
   no issues, swapped SBS/TAB filter graphs passed FFmpeg smoke checks, and
   Linux release plus `.deb` builds succeeded. Keep the toggle off by default
   so existing source ordering is unchanged. Visual testing with tagged
   left-first and right-first stereo samples remains pending; no apt dependency
   was added.
10. mpv hardware decoding: 34 playback settings tests passed, Flutter analysis
    reported no issues, and the Linux release plus `.deb` builds succeeded.
    This host has no mpv CLI or GPU/display for hardware-path verification;
    users must validate Auto-safe with their local driver/codec combination.
    No apt package was added because hardware drivers are system-specific.
11. Subtitle-only bottom margin: the persisted mpv option reuses the configured
    0–30% margin to move mpv subtitles and live captions without cropping the
    video. The geometry graph and settings persistence tests pass; 34 focused
    playback tests, Flutter analysis, Linux release build and `.deb` packaging
    succeeded. Visual subtitle placement needs desktop verification; no apt
    dependency was added.
12. Optional V4L2 audio preview: all 9 focused Linux video/audio device tests
    passed and targeted Flutter analysis reported no issues. Linux release and
    `.deb` builds also pass from the current checkout. The generated package
    metadata includes `gstreamer1.0-alsa` and `gstreamer1.0-pulseaudio`
    alongside the existing `gstreamer1.0-pipewire`. This host has no
    `/dev/video*` or `/dev/snd` devices, so manual capture and A/V
    synchronization tests remain pending.
13. DVB EIT/timeshift and Linux disc audio preference: focused DVB, timeshift
    parser, disc URI, ISO-structure, and playback-settings tests passed
    (47 tests); targeted Flutter analysis reported no issues. The EIT parser
    combines short-event descriptions with matching-language extended-event
    items/fragments and exposes content descriptor codes and parental ratings;
    malformed descriptors do not discard valid short-event data. A synthetic FFmpeg TS
    smoke test mapped DVB program 42 and produced three CSV-listed TS segments.
    The Linux release and `.deb` build both succeeded from the current checkout.
    Package metadata retains the existing `dvb-tools`, `ffmpeg`, and
    `gstreamer1.0-plugins-bad` apt dependencies; no new apt package or direct
    PipeWire library dependency was added. No DVB tuner is attached and the
    host lacks GStreamer's HLS demuxer, so EPG reception, live HLS playback,
    timeshift seeking/retention, and disc-track selection still require manual
    testing on a Debian/Ubuntu desktop. Use a DVB tuner, open a scanned service,
    inspect Program Guide, seek within the rolling window, and observe that the
    saved playback backend does not change. Then open DVD/Blu-ray Settings,
    enter a preferred audio code such as `eng,ind`, test with an mpv-playable
    disc, clear the field, and verify ordinary media retains its previous mpv
    audio-language preference. Toggle Display disc subtitles off and verify
    subtitles are hidden for the disc; switch back to ordinary media and
    confirm mpv's previous subtitle visibility is restored. Confirm the global
    subtitle-enabled setting remains unchanged. VLC and GStreamer intentionally
    ignore the mpv-specific audio-language setting.
14. DVB character decoding: EIT text decoding recognizes UTF-8, UTF-16BE,
    ISO-8859-1/15 selectors, and ISO-6937 combining accents. Tests cover each
    supported encoding and verify that unsupported selected tables are not
    misrepresented as Latin-1. No package dependency was added. Other DVB
    ISO-8859 tables and DVB-specific legacy multibyte sets remain unsupported;
    verify regional broadcasts with a real tuner before claiming full text
    parity.
15. DVD/Blu-ray resume policy: settings and policy tests cover automatic
    resume, prompt accept/decline, start-from-beginning, and unchanged
    non-disc behavior. The prompt is shown only when a remembered optical-disc
    position exists; choosing Start from beginning bypasses the saved position
    and intro skipping for that load. No apt dependency was added. Manual test:
    enable album position retention, play an optical disc past five seconds,
    reopen it with each policy, and verify ordinary media still resumes as
    before. Repeat with mpv and an installed native backend.
16. Remote/IPTV continuation: 12 focused remote and IPTV tests passed,
    targeted Flutter analysis reported no issues, and the Linux release plus
    `.deb` builds succeeded. XMLTV now rejects invalid calendar dates, times,
    offsets, and trailing data; tests cover both file parsing and a loopback
    HTTP guide. The package dependency list is unchanged. FTP/FTPS, S3,
    configured rclone, and provider IPTV services still need testing with
    non-production accounts.
17. Blu-ray playlist chooser continuation: an opt-in mpv-only chooser lists
    libbluray-reported playlists and their IDs, duration, chapter/clip counts,
    and main-title marker; cancelling leaves playback unchanged. Automatic
    main-title selection prefers `bd_get_main_title` and falls back to the
    longest eligible title. Focused Blu-ray parser, Navigator policy, settings,
    and shortcut tests passed; targeted Dart analysis found no issues and
    formatting passed. The native Linux runner target, Flutter Linux release
    build, and `.deb` packaging succeeded. Two existing Navigator widget cases
    (chapter list and optional sections) timed out in `pumpAndSettle`; the
    thumbnail widget case passed. Package metadata is unchanged; no apt
    dependency was added (`libbluray2` and `libbluray-dev` are already used by
    the project). Ubuntu 24.04 VLC 3.0.20 reports libbluray access and demux
    modules in `vlc --list`; the app's `bluray:///...` URI test passes.
    Validation installed host packages `vlc-bin` and `vlc-plugin-base`, not
    new app dependencies. No physical disc was available for end-to-end
    playback. `git diff --check` passes. The chooser is not evidence of
    GStreamer disc navigation or reliable logo/main-feature detection.
18. DVB/Remote-IPTV continuation: EIT parsing now exposes content descriptor
    category codes and country-specific parental-rating descriptors in the
    Program Guide, while ignoring malformed descriptor payloads. The focused
    DVB, remote backend, and IPTV suite passed (24 tests); targeted analysis
    found no issues. No apt dependency was added. Physical tuner EIT behavior
    and live FTP/S3/rclone/IPTV services still require approved, non-production
    test endpoints. Remote/IPTV loopback tests were rerun successfully.

## Current staged plan

### Rencana implementasi bertahap — Control Panel tahap 1 selesai

Status implementasi yang sudah ada di tabel adalah keadaan repo saat analisis,
bukan persetujuan untuk perubahan baru. Untuk permintaan ini dokumen adalah
hasil Tahap 0–1 saja: jangan mengubah kode atau memasang dependency sebelum
persetujuan eksplisit. Setelah disetujui, kerjakan hanya satu kelompok menu
per tahap; pertahankan fitur aktif, lalu jalankan analisis statis, test
terarah, build Linux release, build `.deb`, dan laporkan langkah uji manual
serta bentrok kompatibilitas. Tidak ada dependency apt baru yang diusulkan
dalam rencana saat ini; semua paket runtime yang diperlukan fitur aktif
tercantum di `dist/deb/DEBIAN/control`.

| Urutan usulan | Kelompok menu | Status/gap sasaran | Kesulitan / prioritas |
|---:|---|---|---|
| 1 | Control Panel | Empat tab Audio/Video/Subtitle/Playback selesai untuk scope Linux: EQ/preset, track/output, pemrosesan audio, warna video, subtitle track/sync/position/font, seek/speed/reset 1x, dan A-B. Validasi: 357 test serial, analisis tanpa warning/error, Linux release dan `.deb` lulus. Windows-only output/decoder/pass-through tetap gap. | Sedang / P1 |
| 2 | Playlist | Pengurutan nama/ekstensi/durasi/ukuran/tanggal/acak, pencarian nama/lokasi, seleksi, pembersihan daftar sementara, shortcut remappable Del/Ctrl+Del/Alt+Del, dan shortcut sort tersedia. Ditambah urutan kustom persisten untuk playlist internal/default, pemindahan blok pilihan naik/turun, tambah berkas/folder, copy lokasi, dan rename tab album. Pengaturan load/end dan tipe playlist tetap memakai menu yang ada. Validasi akhir: 357 test serial, analisis tanpa warning/error, build Linux release, dan `.deb` lulus. Sisa: metadata judul/rilis, shortcut Ctrl+3/0, bulk edit lanjutan, dan Recycle Bin Windows. | Sedang / P2 |
| 3 | Audio | Tahap Audio menambahkan pintasan remappable `Ctrl+Alt+Shift+Up` untuk menaikkan volume sink sistem Linux 5% per tekan (maksimum 100%), memakai helper `pactl` yang sudah ada. Channel selection, sync, balance, sample rate, pitch/voice effects, output layouts, EQ, device selection, dan audio-only recording sudah tersedia dengan batasan backend di Control Panel/Audio. Tersisa: volume per-channel lanjutan, PCM bit depth/output mode/pass-through, second device, recorder dialog, LFE/redirection, serta UI decoder/muxer Windows-only. Tidak ada apt dependency baru; `pulseaudio-utils` dan `ffmpeg` sudah terdaftar. | Tinggi / P2 |
| 4 | Filters | Custom mpv video/audio filter graphs kini dapat diaktifkan/nonaktifkan terpisah dari Filters menu tanpa menghapus teks, dan statusnya tersimpan; filter lama tetap aktif secara default. Source/splitter dan decoder priority tetap backend-owned; DirectShow/DMO/MFT/DLL/D3D11/DXVA adalah Windows-only. No new apt dependency. | Tinggi / P2 |
| 5 | Frame Size | Selesai untuk Linux: presentasi texture memiliki skala/posisi terbatas, preset bawaan dan kustom, margin fullscreen, pengingat perubahan terpisah, dan shortcut numpad yang dapat di-remap. Resize output, crop Geometry, dan Pan & Scan tetap fitur terpisah; sink GStreamer eksternal tidak mendukung scale/position. GUI visual X11/Wayland masih perlu verifikasi. Tidak ada apt dependency baru. | Sedang / P2 |
| 6 | Aspect Ratio | Linux mpv selesai: mode fit/presentasi dan override ratio tersimpan terpisah dari crop; custom width/height dibatasi 1–10000; Ctrl+F5/F6 dapat di-remap. Tidak mengganti Video > Geometry crop atau fullscreen Keep AR/Stretch. GStreamer/VLC mendapat batasan eksplisit; auto-switch fullscreen margin, TV-OUT, dan kalibrasi perangkat tidak diterapkan. GUI visual masih perlu uji. Tidak ada apt dependency baru. | Sedang / P2 |
| 7 | Window Size | Linux `.deb` selesai untuk menu ukuran kerja-desktop, ukuran kustom/video, pengaturan empat persentase, penempatan/nudge, dan shortcut remappable. Auto-adjust saat playback, tray/taskbar, mode maximize terpisah, dan target layar lain tidak diterapkan. Uji manual X11/Wayland masih perlu. | Sedang / P2 |
| 8 | Skins | Implementasi subset Linux selesai: logo lokal saat tidak ada media dengan Center/Tile/Stretch/Fit, path tersimpan, serta hapus/error untuk file hilang. Tetap gap: logo saat mulai/random, palette HSB/RGB dan skin/theme Windows. Jangan impor `.dsf`/XML. Tidak ada apt dependency baru. | Rendah–sedang / P3 |
| 9 | Misc | **Stay on top** serta Configuration Management selesai untuk Linux: preset snapshot dapat ditambah, diduplikasi, diaktifkan, diurutkan, diganti nama, diperbarui, dihapus, serta diimpor/diekspor satu per satu sebagai JSON tervalidasi. Aturan otomatis mendukung nama file/album, durasi, dimensi, FPS, rasio aspek, FourCC tepat, dan sumber daya AC/baterai bila sysfs tersedia. Metadata lokal memakai `ffprobe`; urutan pertama yang cocok diterapkan sebelum media dibuka. Transfer seluruh koleksi, beberapa kondisi lanjutan, dan opsi Misc lain tetap gap; tray/taskbar, Registry, dan API Windows tidak diterapkan. `ffmpeg`/`ffprobe` sudah menjadi dependency `.deb`; tidak ada paket apt baru. | Rendah–sedang / P3 |
| 10 | Preferences | Linux-capable subset implemented: persisted General/Playback/Keyboard choices, mouse/touch actions, update notices, startup/window policies, screen-saver inhibition, desktop-portal global shortcuts, MPRIS, tray, and links to existing feature dialogs. Windows APIs, unsafe external scripts, window-position restore, and unsupported backend controls remain excluded. Build-only tray prerequisites: `libx11-dev`, `libxi-dev`; no runtime apt package added. Runtime/static/build verification remains pending. | Tinggi / P2 |
| 11 | Playback/System Info | Dialog Linux diperluas dengan backend, playback, OS/app, ffprobe stream/container local, `/proc` processor/memory, refresh, dan copy summary. Validasi: 359 test serial, analisis tanpa warning/error, Linux release dan `.deb` lulus. Windows process/Direct3D/memory/registry tidak diterapkan. | Sedang / P3 |
| 12 | About | F1 opens the app identity dialog with logo, package version/build, description, platform/Dart runtime, source repository, GPL v3 license, and copy-app-info. Validasi: 360 test serial, analisis tanpa warning/error, Linux release dan `.deb` lulus. PotPlayer copyright/version-history text is not reused. | Rendah / P3 |

Kelompok Navigate/Open, dasar Playback, Subtitles, Tools, dan sebagian besar
Video telah memiliki implementasi Linux yang dijabarkan di tabel di atas.
Analisis `Open.pdf` di bawah mencatat sisa gap yang belum tercakup oleh
implementasi tersebut. Prioritas adalah urutan usulan, bukan persetujuan
implementasi.

### Playback.pdf — inventaris, persetujuan, dan implementasi

Inventaris [`Playback.md`](inventory/Playback.md) mencakup 73 halaman screenshot.
Halaman 16–56 adalah Album/Playlist dan sudah diarahkan ke kelompok pemiliknya;
tidak dihitung ulang sebagai pekerjaan Playback. Bookmark, A-B, repeat,
intro/outro, seek, posisi resume, speed rate, seek thumbnail, dan GStreamer
seamless masing-masing memiliki dukungan yang harus dipertahankan. Pengguna
menyetujui semua kelompok kandidat Playback. Kode telah diterapkan tanpa
dependensi apt baru; validasi gabungan dan build `.deb` lulus.

| Urutan usulan | Kelompok menu | Rencana dan batasan | Kesulitan / prioritas |
|---:|---|---|---|
| 0 | Existing Playback + overlap Album/Playlist | Tidak ditulis ulang: pertahankan transport, posisi resume otomatis, seek configurable, bookmarks/A-B dasar, repeat playlist/item, random-next, per-backend chapter navigation, dan best-effort GStreamer seamless. Album/Playlist pp. 16–56 tetap mengikuti tahap pemilik fitur. | Sudah ada / tidak ada perubahan |
| 1 | Playback > Jump (pp. 7–9) | **Diterapkan:** menu jump-to-time/relative, posisi tengah dan sebelum akhir, interval configurable, frame step khusus Linux/mpv, dan pintasan `G` remappable. Keyframe/scene browser tidak dibuat tanpa API/data yang bisa diverifikasi. | Sedang–tinggi / P1 |
| 2 | Playback > Speed (pp. 10–11) | **Diterapkan:** pilihan kecepatan/reset dan persistensi opt-in; mpv mendukung pitch preservation, pitch shifting, Rubber Band, dan FFmpeg `atempo`. Backend lain mempertahankan rate native. | Sedang / P2 |
| 3 | Playback > Skip (pp. 12–15) | **Diterapkan:** intro/outro, interval custom maju, serta toggle per interval untuk lewati saat backward seek; reverse-speed playback dan chapter-title matching tetap tidak diklaim. | Sedang–tinggi / P2 |
| 4 | Playback > Chapter/Bookmark (pp. 2–6) | **Diterapkan:** editor memakai storage bookmark, filter file/playlist, pencarian, ubah nama/waktu, thumbnail, auto-delete, prompt, urutan manual, dan PBF bookmark PotPlayer-compatible dengan presisi milidetik. Submenu kini punya opsi (default aktif) untuk menampilkan bookmark video saat ini dan melompat langsung ke item yang dipilih. Preset judul Prologue/Opening/Ending/Preview belum ada. | Sedang / P2 |
| 5 | Playback > A-B Repeat (pp. 57–59) | **Diterapkan:** quick-repeat sementara (mpv), interval configurable, dan nudging titik A/B; daftar A-B tersimpan/PBF tetap dipertahankan. Integrasi repeat subtitle/marked-section tidak ditambahkan karena semantik dan data sumber tidak tersedia. | Sedang–tinggi / P2 |
| 6 | Playback Settings (pp. 1, 66–73) | **Diterapkan:** toggle thumbnail preview, waktu pada preview, dan pause saat mouse-drag seek. Default mempertahankan preview/time yang sudah tampil dan tidak pause. Resume video sudah otomatis tersimpan; tidak ditambah toggle duplikat. | Sedang / P2 |
| 7 | Seamless Playback (pp. 63–65) | **Diterapkan:** next-item queue opt-in untuk mpv, GStreamer, dan VLC; VLC memakai media-list player, tetapi gapless output tidak dijamin. Multi-file preload/combine, stream shift, dan audio-storage controls tetap di luar dukungan. | Tinggi / P2 |

Tidak ada dependensi apt baru untuk implementasi Playback. Perubahan memakai
Flutter/Dart, media_kit/mpv, dan native GStreamer/VLC yang sudah ada. Risiko
bentrok utama ialah shortcut `Jump`
dengan bindings remappable yang sudah aktif, pilihan seek yang ada, Navigator
chapter/subtitle, posisi resume otomatis, dan batas perilaku tiap backend.

Validasi setelah seluruh kelompok Playback diterapkan: `flutter analyze`
lulus tanpa temuan; lima suite fokus (`playback_settings_test`,
`ab_loop_policy_test`, `playback_jump_policy_test`, `playback_policies_test`,
`native_playback_backend_controller_test`) lulus, total 70 test. `flutter build
linux --release` dan `./dist/build.sh deb` juga lulus. Paket yang dihasilkan:
`build/reinplayer_1.1.0_linux_amd64.deb`. Tidak ada dependensi apt baru.

Langkah uji manual:
1. **Jump:** buka Playback > Jump, coba waktu absolut dan relatif pada durasi
   diketahui, lalu remap `G`; pastikan frame-step muncul hanya pada Linux/mpv.
2. **Speed/Skip:** coba reset/step kecepatan, matikan lalu hidupkan Keep speed
   changes dan buka media baru; matikan master skip lalu pastikan intro/outro
   tidak dijalankan, kemudian aktifkan lagi.
3. **Bookmark:** buka editor, pindah filter file/playlist, cari nama/waktu,
   ubah nama dan waktu, pilih beberapa bookmark lalu geser batch, hapus satu;
   verifikasi overlay lama dan tombol navigasi bookmark tetap sinkron.
4. **A-B:** pada mpv jalankan quick-repeat, stop, lalu uji nudging A/B dan
   saved segment/PBF yang ada. Backend non-mpv tidak menampilkan quick-repeat.
5. **Seek settings:** ubah toggle thumbnail/waktu, lalu drag progress bar
   dengan pause-on-seek aktif dan nonaktif. Pastikan playback hanya dilanjutkan
   jika semula berjalan, media yang sama masih aktif, dan click-to-seek tidak
   berubah.

### Open.pdf — inventaris selesai; implementasi bertahap

Inventaris [`Open.md`](inventory/Open.md) meninjau semua 84 halaman screenshot.
Pencocokan kode mengonfirmasi bahwa file, URL, folder, remote, clipboard,
subtitle, screen capture, V4L2/DVB, dan input DVD/Blu-ray sudah memiliki
implementasi Linux dalam berbagai tingkat dukungan. Jalur `.deb` diverifikasi
dari `flutter build linux --release` dan [`dist/build.sh`](../dist/build.sh)
dengan metadata runtime di [`control`](../dist/deb/DEBIAN/control); apt
dependency native build dibaca dari [`linux/CMakeLists.txt`](../linux/CMakeLists.txt)
dan workflow Linux, bukan README.

| Urutan usulan | Kelompok menu | Rencana dan batasan | Kesulitan / prioritas |
|---:|---|---|---|
| 0 | Open > Files, URL, folder, clipboard, remote, subtitle, serta media DVD/Blu-ray yang sudah didukung | Sudah ditinjau; tidak ditulis ulang. Pertahankan filter, riwayat, pemuatan subtitle, pembukaan perangkat/media, dan binding yang berfungsi. Ctrl+Y memakai item aktif, item terakhir yang berhasil dimuat pada sesi berjalan, atau path lokal terakhir yang tersimpan setelah restart; URL tidak disimpan sebagai fallback. | Selesai untuk dukungan yang tersedia |
| 1 | Open > Screen Capture / Device Settings (pp. 33–51) | **Live desktop video capture diimplementasikan** sebagai sumber terpisah melalui portal ScreenCast/PipeWire dan GStreamer. Alt+D sudah diaudit terhadap modifier mask dan ditambahkan sebagai shortcut Device Settings Linux yang remappable. Pertahankan screenshot PNG; validasi izin, pembatalan, pembersihan sesi, serta portal Wayland dan X11. Jangan meniru DXGI/DirectDraw/Game Capture. DVB EPG/timeshift tetap terpisah. | Tinggi / P1 |
| 2 | Open > Webcam / Analog TV (pp. 52–53) | **Pilihan format video V4L2, preview audio, dan timeshift opt-in diimplementasikan**: hanya mode diskret dari `v4l2-ctl` ditampilkan dan diterapkan atas pilihan eksplisit. Preview audio off secara default; pengguna memilih sumber `Audio/Source` GStreamer dari PipeWire/PulseAudio/ALSA untuk pipeline A/V yang sama. Timeshift merekam H.264/opsional AAC ke HLS lokal, menyimpan hingga 900 segmen (target 4 detik, sekitar 60 menit tanpa batas byte), lalu membuka playlist dengan backend pilihan. Tes perangkat fisik untuk sinkronisasi, seek, keberlanjutan saat jeda, dan pembersihan buffer masih diperlukan. Uji manual: pilih backend, buka Device Settings, pastikan timeshift default mati; aktifkan timeshift, opsional pilih audio, dan buka device. Tunggu segmen pertama, seek/pause sambil memastikan capture berlanjut, lalu stop dan verifikasi output temporer dibersihkan. Ulangi tanpa timeshift untuk memastikan live video/audio lama tetap berfungsi. | Sedang / P2 |
| 3 | Open > Digital TV (DVB) (pp. 54–56) | **Sebagian diterapkan.** Parser EIT membaca short-event serta extended-event descriptors (termasuk fragment bernomor dan pasangan item/deskripsi), content category codes, dan parental-rating descriptors untuk program guide; descriptor dengan payload malformed diabaikan. `dvbv5-zap --record --all-pids` masuk ke FFmpeg stream-copy segmenter, buffer HLS loopback dibatasi 2 GiB atau 60 menit (yang tercapai lebih dulu), playback mempertahankan backend pilihan. Pemindaian layanan/channel yang ada dipertahankan; XMLTV IPTV tetap terpisah. Belum divalidasi dengan tuner fisik; tabel karakter regional lain, descriptor EIT lain, dan kontinuitas/semantik versi jadwal lengkap masih terbatas. BDA, CLSID, dan selector Microsoft tidak kompatibel. | Tinggi / P1 |
| 4 | Open > DVD/Blu-ray Settings (pp. 57–65) | **Sebagian diterapkan.** Pengaturan Linux menyimpan preferred audio language untuk mpv (`alang`), switch Display disc subtitles (memakai `sub-visibility` pada mpv dan track-disable API pada backend lain), kebijakan resume otomatis/prompt/mulai dari awal, filter durasi playlist, pilihan mpv untuk memilih main title libbluray, dan chooser playlist per disc opt-in. Chooser menampilkan ID, durasi, chapter/clip, serta penanda main title; membatalkan tidak memulai playback. Pemilihan otomatis dapat melewati menu, tetapi tidak menjamin skip logo atau deteksi film utama. Nilai subtitle untuk setting lama mengikuti preferensi global; preferred subtitle languages tetap memakai `slang`. CLSID adalah konsep COM/DirectShow Windows dan tidak berlaku di Linux; chooser playlist ini bukan navigator disc lengkap. Dukungan HDMV stream GStreamer tidak dengan sendirinya menyediakan source disc, navigasi, menu, atau BD-J. Mode seamless/normal Blu-ray berbeda dari seamless antarmedia dan tidak dipetakan. Uji manual dengan disc nyata tetap diperlukan. | Sedang / P2 |
| — | Open > Windows-only capture/device/drive APIs (pp. 41–68, 84) | Tidak diimplementasikan sebagai API Windows. Gunakan alternatif Linux di atas hanya jika perilakunya jelas dan tidak diklaim sebagai parity persis. | Tidak bisa di Linux / tidak diprioritaskan |

Runtime `.deb` sekarang menambahkan `gstreamer1.0-pipewire` untuk plugin sumber
PipeWire GStreamer, `gstreamer1.0-pulseaudio` untuk sumber PulseAudio, dan
`gstreamer1.0-alsa` untuk sumber ALSA. `gstreamer1.0-pipewire` menarik
dependency runtime PipeWire secara transitif: Ubuntu 22.04 menggunakan
`libpipewire-0.3-0`, sedangkan Ubuntu 24.04 Noble menggunakan
`libpipewire-0.3-0t64`. Karena aplikasi tidak memanggil API PipeWire C, library
runtime tidak ditambahkan sebagai dependency langsung dan
`libpipewire-0.3-dev` tidak diperlukan. Build memakai
`gio-unix-2.0` dari paket apt `libglib2.0-dev` untuk menerima FD portal.
Runtime `.deb` juga mendeklarasikan `curl`, `libsecret-tools`, `rclone`, `v4l-utils`,
`dvb-tools`, `libdvdnav4`, `libbluray2`, dan `udisks2` untuk dukungan Open
Linux yang ada; `ffmpeg`, `xdg-desktop-portal`, dan `xdg-desktop-portal-gtk`
juga sudah tercantum.

DVB EPG/timeshift dan DVD/Blu-ray audio-language preference tidak menambahkan
paket apt baru. DVB memakai `dvb-tools` (`dvbv5-zap`), `ffmpeg`, dan paket
`gstreamer1.0-plugins-bad` yang sudah menjadi dependency `.deb` untuk HLS.
Tuner fisik diperlukan untuk validasi end-to-end; `hlsdemux` tidak tersedia
di host validasi saat ini.

Langkah uji manual live capture:
1. Pada sesi Wayland dengan portal ScreenCast dan PipeWire, pilih Open > Live
   Screen Capture, izinkan dan pilih layar, lalu pastikan desktop tampil sebagai
   video bergerak di Flutter texture.
2. Ulangi pada sesi X11 yang menyediakan portal ScreenCast; bila penyedia portal
   tidak menawarkan ScreenCast, pastikan error ditampilkan dan bukan dianggap
   berhasil.
3. Batalkan dialog izin dan pastikan pesan pembatalan terlihat; mulai capture
   lagi lalu Stop, ganti backend, buka berkas biasa, dan tutup aplikasi untuk
   memeriksa sesi/FD dibersihkan.
4. Pastikan Open > Screen Capture yang menyimpan PNG tetap berfungsi terpisah.
5. Tekan Alt+D dan pastikan dialog Device Settings terbuka; periksa Ctrl+D
   (developer log) dan Ctrl+Alt+D (Blu-ray) tetap memiliki binding masing-masing.
6. Dengan webcam/tuner V4L2, tekan Alt+D, pilih perangkat, buka Device Settings,
   dan pastikan dropdown hanya berisi format/ukuran/frame-rate yang dilaporkan
   perangkat oleh `v4l2-ctl --list-formats-ext`. Pilih satu mode, terapkan,
   lalu pastikan perangkat menerima format tersebut; juga uji perangkat tanpa
   mode diskret dan pastikan tidak ada opsi palsu. Preview audio V4L2 sudah
   tersedia secara opsional; sinkronisasi dan timeshift untuk sumber V4L2 tetap
   memerlukan perangkat untuk validasi atau implementasi lanjutan.

Validasi di lingkungan ini: `flutter analyze` untuk file Dart yang berubah dan
tes terarah `native_playback_backend_controller_test.dart`,
`linux_video_devices_test.dart`, dan `open_shortcuts_test.dart` lulus. Linux
release bundle dan paket `.deb` berhasil dibangun setelah sementara menambahkan
satu tanda kurung penutup pada sintaks yang rusak di
[`navigator_dialog.dart`](../lib/features/player_frame/views/navigator_dialog.dart);
perubahan sementara itu sudah dibatalkan karena tidak terkait dengan fitur ini.
Build normal dari checkout tetap terhalang kesalahan sintaks pre-existing pada
file tersebut. Uji interaksi portal/PipeWire langsung di Wayland dan X11 belum
dilakukan.

Tahap URL/riwayat menambahkan penghapusan satu entri riwayat. Test terarah
memverifikasi bahwa entri lain tetap ada dan daftar tersimpan di storage;
seluruh test pintasan/bahasa terarah lulus dan analisis Dart terhadap file
yang berubah tidak menemukan masalah. Linux release dan `.deb` berhasil
dibangun; metadata dependency runtime tidak berubah. Uji interaksi GUI masih
perlu dilakukan pada desktop Debian/Ubuntu.

Lanjutan Open URL menambahkan opsi **Store only URLs entered here**. Saat
aktif, playback URL dari saved favorite tidak dicatat, sedangkan URL yang
dimasukkan langsung tetap dicatat; default off menjaga perilaku sebelumnya.
Preferensi disimpan di settings dan tidak menambah dependency apt. Tes
memeriksa default, persistensi, serta keputusan sumber URL.
Uji manual: buka Open URL dan pastikan opsi awal tidak dicentang; putar URL
favorit dan periksa riwayat, lalu centang opsi dan pastikan pemutaran favorit
berikutnya tidak menambah entri sementara URL yang diketik langsung tetap
masuk riwayat.

Tahap **Process subtitles** menambahkan mode per-dialog untuk memuat URL
subtitle HTTP(S) SRT/VTT/ASS/SSA (maks. 16 MiB) ke media yang sedang diputar
dengan backend mpv. URL diunduh ke memori, tidak dicatat sebagai media URL,
dan dapat diambil ulang dengan Reload Subtitle. Mode ini default off; URL
biasa tetap membuka media seperti sebelumnya. Tidak ada dependency apt baru;
`http` sudah menjadi dependency aplikasi. Uji manual: putar media dengan mpv,
centang Process subtitles dan masukkan URL subtitle yang didukung; pastikan
subtitle dimuat tanpa mengganti media, lalu gunakan Reload Subtitle. Matikan
checkbox dan pastikan URL media masih membuka media seperti biasa.

Tahap DVD/Blu-ray menambahkan preferensi bahasa audio khusus mpv, switch
visibilitas subtitle disc, dan kebijakan resume otomatis/prompt/mulai dari
awal. Subtitle mengikuti preferensi global pada setting lama dan aktif untuk
setting baru; visibilitas mpv sebelum disc dipulihkan setelah berpindah media.
Subtitle language masih menggunakan pengaturan Subtitle yang sudah ada.
Pemilihan playlist terpanjang secara langsung dapat melewati menu Blu-ray,
tetapi tidak menjamin skip logo atau pemilihan film utama. CLSID tidak berlaku
di Linux; navigator per disc belum diekspos. GStreamer HDMV stream support
tidak setara dengan sumber/navigasi disc lengkap, dan mode Blu-ray
seamless/normal tidak dipetakan ke seamless antarmedia. Tidak ada dependency
apt baru. Uji dengan DVD/Blu-ray nyata masih diperlukan.

Tahap Screen Capture/Device Settings menambahkan switch untuk kontrol boolean
dan dropdown untuk kontrol V4L2 bertipe menu/intmenu yang diekspos
`v4l2-ctl --list-ctrls-menus`; nilai pilihan divalidasi terhadap kontrol/menu
driver sebelum diterapkan. Tidak ada dependency apt baru (`v4l-utils` sudah
ada sebagai dependency `.deb`). Verifikasi UI dan perubahan perangkat masih
memerlukan kamera/tuner V4L2 nyata. Perekaman desktop video dan pengaturan
BDA/CLSID Windows tetap gap; DVB EIT/timeshift dibahas pada tahap tersendiri.

Tahap Webcam/Analog TV menambahkan parser mode V4L2 dan pemilih format video
untuk ukuran serta frame-rate diskret yang benar-benar dilaporkan driver.
Pilihan tidak diterapkan sampai pengguna menekan **Apply format**. `v4l-utils`
(`v4l2-ctl`) sudah merupakan dependency runtime `.deb`, sehingga tidak ada
dependency apt baru. Parser memiliki tes untuk banyak format/fps, interval
kontinu, dan nilai tidak valid; pengaturan terhadap kamera/tuner fisik masih
perlu diuji manual. Preview audio tersedia secara opsional. Lanjutan timeshift
V4L2 menambahkan recorder HLS terpisah, audio opsional, penantian segmen awal,
playback seekable melalui backend terpilih, dan cleanup saat stop/pergantian
sumber. Paket apt tidak berubah; hardware dan kegagalan runtime recorder tetap
perlu divalidasi manual.

Tahap Navigate > Navigator Settings menambahkan pemilihan folder beranda
Linux, validasi direktori, serta preferensi lebar pane (120–440 px, default
235), opacity (10–100%, default 100%), dan skala teks (75–150%, default
100%), toggle visibilitas Desktop, Downloads, Videos, Music, Pictures, dan
Documents (default tampil; lokasi hanya muncul jika foldernya ada), serta toggle
tampilan pencarian nama file (default tampil), pilihan
tampilan daftar/ubin/Detail (default daftar; Detail menampilkan jenis, ukuran,
dan waktu perubahan), ukuran jendela
Automatic/preset/Fullscreen/Custom (default Automatic), warna latar dasar
custom (default `#1D1D1D`), warna panel terpisah (default mengikuti warna latar),
warna teks utama (default putih), dan font family sistem opsional (kosong memakai
font app). File Navigator juga menampilkan removable dan network mount yang
ditemukan di `/proc/self/mountinfo`. Perubahan diterapkan ke Navigator yang
sedang terbuka; folder dan preferensi digunakan saat F3, menu Navigate, dan
Default Open Action membukanya kembali. Visibilitas lokasi removable/network
dapat diatur terpisah (default tampil). Bagian Album, URL, dan Menu juga bisa
disembunyikan; File tetap tersedia. Quick locations mengikuti
`user-dirs.dirs` XDG (termasuk nama folder lokal) dengan fallback ke folder
standar Linux saat konfigurasi tidak ada atau tidak valid. Tidak ada dependency
apt baru; pemilih direktori memakai
`file_picker` yang sudah menjadi dependency aplikasi. Thumbnail video,
Pratinjau hover opsional untuk gambar lokal BMP/GIF/JPEG/PNG/WebP sudah
tersedia; thumbnail video dan rollover untuk tipe lain tetap gap. Kategori
sumber Navigator tambahan juga belum tersedia. Uji manual:
ubah slider dan folder Home, simpan, verifikasi tampilan serta daftar berubah;
sembunyikan satu lokasi cepat dan pastikan hanya lokasinya yang hilang; ganti
List/Tiles/Details/Thumbnails, ukuran jendela, warna latar, dan font family
lalu verifikasi konten tetap bisa dicari serta dibuka. Pada Thumbnails, pastikan
gambar lokal tampil langsung dan thumbnail video lokal dimuat saat item terlihat;
tutup dan buka Navigator untuk memeriksa persistensi; reset Home ke system home
dan verifikasi lokasi Home; mount
removable/network filesystem dan verifikasi path tampil sebagai lokasi cepat.

Belum ada dependency baru yang diusulkan. Runtime `.deb` saat ini menggunakan
paket apt dalam [`dist/deb/DEBIAN/control`](../dist/deb/DEBIAN/control);
dependency native build dideklarasikan terpisah di workflow Linux dan
[`linux/CMakeLists.txt`](../linux/CMakeLists.txt). Jika tahap mendatang
memerlukan dependency, perubahan akan menyebut nama paket apt runtime dan
paket `-dev` build secara terpisah, memeriksa ketersediaannya pada Debian/
Ubuntu yang ditargetkan, serta melaporkan konflik versi/ABI sebelum mengubah
metadata. WebKitGTK saat ini memilih ABI 4.1 atau 4.0 saat build; paket runtime
yang dipakai masing-masing adalah `libwebkit2gtk-4.1-0` atau
`libwebkit2gtk-4.0-37`.

The approved Tools stage now includes the in-app Linux Browser window, screenshot
preview area selection, and two-region PIP composition in addition to F9 and
Ctrl+Alt+F5. The Browser is a separate GTK/WebKitGTK window owned by the player
process. Capture-area selection dims the screenshot preview outside the
selection; it does not create a persistent global overlay. The PIP result is a
composed PNG, not live picture-in-picture playback. Other Tools menu groups
were not changed.

Validation on Flutter 3.35.1 / Ubuntu 24.04: focused capture-composition,
settings persistence, shortcut and localization tests passed; targeted Dart
analysis reported no issues; the Linux release build and `.deb` packaging
succeeded. The generated package depends on `libwebkit2gtk-4.1-0`. Its
build-time headers are supplied by apt package `libwebkit2gtk-4.1-dev`; the
existing native build headers are also build-only and are not `.deb`
dependencies. Desktop interaction could not be tested in the headless
environment.

Continue one menu group at a time, preserving implemented behavior and
validating with static analysis, focused tests, a Linux release build, `.deb`
packaging, and manual test steps before moving on.

1. **Tools (P1):** implemented for this stage. Keep the WebKitGTK browser,
   preview-based region selection, portal capture, and PNG PIP composition.
   Remaining Windows-specific capture options and empty online-subtitle/scene
   tabs are not Linux requirements.
2. **Playback (P1, implemented for this stage):** repeat-current/repeat-playlist,
   opt-in random-next playback, bounded time-based intro/outro skipping,
   previous/next chapter navigation using each backend's native support, and
   portable playback preferences are implemented. Opt-in seamless transitions
   use GStreamer's same-pipeline preload where available; mpv, VLC, and
   unsupported GStreamer sources use normal transitions. Preserve current
   transport, position restoration, playlist-end options, shuffle action,
   bookmarks and A-B loops. Screen-saver inhibition and Windows-only Registry/
   INI, Recycle Bin, and process-priority actions are excluded.
   Playlist/Album pages and operations in Playback.pdf remain in those groups.
3. **Album/Favorites:** implemented editor management using existing album
   storage. Verify add/edit/order/play flows, URL favorites, and the Linux
   picker behavior before moving on.
4. **Playlist:** visible-list sorting, filename/path search, multi-selection,
   select all/invert, remove-selected/unselected/all, duplicate cleanup, and
   missing-local-item cleanup are implemented without changing source files or
   playlist storage. Add remaining safe actions incrementally; first establish
   whether they operate on a scanned folder, a read-only external list, or a
   mutable queue before exposing persistent remove/reorder shortcuts.
5. **Subtitles:** Linux-capable style, local loading, sync steps, cue editing,
   translation, and audio-stream selection are implemented in their existing
   feature owners. Preserve the current backend limits and defaults; remaining
   Windows APIs, unverified provider APIs, and unsafe automatic search remain
   documented rather than inferred from screenshots.
6. **Audio:** add supported equalizer/output/effect controls only after
   confirming the selected backend and apt runtime capabilities.
7. **Video (proposal; approval pending):** follow the focused phases below.
8. **Filters:** add supported filters; replace exact Windows-only filters with
   clearly labeled Linux alternatives where feasible.
9. **Frame Size:** implemented bounded presentation scaling, position, presets,
   margins, and remappable numpad actions for Linux texture surfaces; external
   GStreamer sinks cannot be scaled or moved by Flutter.
10. **Aspect Ratio:** Linux mpv presentation modes and ratio overrides are
    implemented; native GStreamer/VLC, fullscreen threshold automation, and
    Windows output-device calibration remain unsupported.
11. **Window Size:** Linux bounded work-area presets, video/custom dimensions,
    persistent desktop percentages, placement actions, and remappable shortcuts
    are implemented. Automatic playback thresholds, tray integration, and
    cross-display placement remain unsupported or desktop-specific.
12. **Control Panel (P1, stage 1 complete):** the existing dialog now exposes
    Audio, Video, Subtitle, and Playback tabs and remappable F7, reusing current
    controllers without duplicating or rewriting their owning features.
    Equalizer/presets remain a separate gap.
13. **Skins:** the Linux idle-logo subset is implemented; preserve Flutter
    theming and exclude Windows-only skin formats.
14. **Misc:** Linux Stay on top and the supported settings-preset subset are
    implemented. Preserve machine-specific settings and report the remaining
    automatic-rule and Windows-only gaps in [`inventory/Misc.md`](inventory/Misc.md).
15. **Preferences:** add preference pages without replacing current settings.
15. **Playback/System Info:** add Linux-relevant diagnostics, excluding
    Windows-only driver/API fields.

The Navigate/Open groups and English (US)/Indonesian language restriction
already exist; preserve working behavior and make only approved changes for
the specific gaps above.

The approved Tools stage adds apt runtime dependency `libwebkit2gtk-4.1-0`
(or `libwebkit2gtk-4.0-37` for an ABI 4.0 build). The corresponding `-dev`
package is used only to build the Linux runner and is not a `.deb` runtime
dependency. No new Dart package was added.

## Implementasi tahap saat ini — Open: DVD/Blu-ray dan Remote/IPTV

Status di bawah merujuk kode Linux saat ini; keadaan screenshot tidak dianggap
default pabrik. Tahap Navigator sebelumnya sudah menambahkan kategori dan
thumbnail yang didukung Linux. Tahap ini menambahkan pemilihan main-title/playlist Blu-ray secara opsional
untuk mpv dan preflight listing pada alur Connect remote. GStreamer Blu-ray,
kontrol Windows-only, dan validasi pada perangkat/layanan nyata tetap dicatat
sebagai batas atau pekerjaan manual.

| Fitur | Sumber bukti dan halaman/gambar | Status | Bukti di kode | Cara implementasi yang diusulkan | Kesulitan | Prioritas |
|---|---|---|---|---|---|---|
| Navigator: thumbnail video, rollover/preview umum, warna teks sekunder, kategori sumber tambahan, Subtitle Navigator terpisah, dan daftar/judul chapter | `Open.pdf` pp. 17–32; `Navigate.pdf` pp. 2–5; `Playback.pdf` pp. 7–9 | Sebagian; hover/Subtitle Navigator terpisah/auto-skip diterapkan; sebagian tes dan build lulus, uji manual pending | `navigator_dialog.dart` menampilkan metadata saat hover pada Album/URL/Remote/Bookmarks/Current File/Subtitle/Chapters; preview lokal dan file Thumbnail tetap ada. URL tooltip menyamarkan user-info, query, dan fragment. `SubtitleNavigatorDialog` dapat dibuka terpisah dan shortcut Ctrl+Shift+S dapat di-remap. Auto-skip judul chapter opt-in, mpv-only, dan menggunakan keyword yang disimpan di Navigator Settings; kecocokan judul diarahkan ke awal chapter berikutnya. Default auto-skip dan hover tetap mati. Warna sekunder dan section kategori yang tersedia tetap dipertahankan; pane PotPlayer lain yang tidak ada tetap di luar scope. Tes helper, settings, dan shortcut terarah lulus; dua kasus widget Navigator (chapter list dan optional sections) mengalami `pumpAndSettle` timeout, sedangkan widget thumbnail lulus. Analisis Dart serta build release/`.deb` lulus. | Uji manual preview lokal/remote dengan memastikan tidak ada network request dan URI sensitif tersamarkan; remap shortcut; tes chapter cocok/tidak cocok, toggle off, akhir daftar, serta backend non-mpv. Selidiki timeout widget Navigator terpisah dari kebutuhan uji perangkat. Tidak ada apt dependency baru. | Sedang | P1 |
| Screen capture: frame rate dan filter/smoothing Linux | `Open.pdf` pp. 33–51; `Tools.pdf` pp. 1–15 | Sebagian; opsi Windows-only tidak berlaku | `screen_capture_settings_modal.dart` menyimpan pilihan FPS 1–60 (nilai yang sama dengan daftar PDF, default 30) dan toggle Gaussian smoothing khusus Linux live desktop capture. `native_playback_backend_controller.dart` meneruskan opsi ke `rein_player_backend_plugin.cc`; pipeline PipeWire memakai `videorate` untuk membatasi FPS dan `gaussianblur` saat smoothing diaktifkan. Still screenshot/PIP tetap terpisah. | Pertahankan jalur screenshot PNG dan PIP. Uji portal Wayland/X11 pada 1, 30, dan 60 FPS serta smoothing off/on; periksa penggunaan CPU dan pastikan screenshot tetap tak berubah. Paket `gstreamer1.0-plugins-base` (videorate) dan `gstreamer1.0-plugins-bad` (gaussianblur) sudah ada di control file `.deb`; tidak ada dependensi apt baru. DXGI/DirectDraw, capture window/area, game capture, dan filter Windows/Daum tetap di luar target. | Sedang | P2 |
| Webcam/Analog TV dan DVB | `Open.pdf` pp. 33–56 | Sebagian; parser EIT diperluas, validasi perangkat nyata masih diperlukan | `linux_video_devices.dart`, `linux_v4l2_timeshift.dart`, `linux_dvb.dart`, dan `linux_dvb_timeshift.dart` memakai V4L2/DVB, GStreamer/FFmpeg, parser EIT dan HLS. EIT kini memaparkan short/extended event, content category codes, dan rating usia berbasis negara; descriptor malformed diabaikan. Encoding ISO-8859 lain dan semantik versi/segment/tabel jadwal penuh masih terbatas; alur bukan BDA. | Uji tuner fisik, karakter regional, pembaruan versi/segmen EIT, dan timeshift pada Debian/Ubuntu sebelum klaim kesiapan. Lanjutkan hanya pada gap EIT yang dapat direproduksi; jangan porting BDA, CLSID, atau tuning API Windows. | Tinggi | P2 |
| DVD/Blu-ray | `Open.pdf` pp. 57–73 | Sebagian; pemilih playlist mpv ditambahkan, build lulus, fisik belum tervalidasi | `controls_controller.dart`, `linux_disc_settings_dialog.dart`, `blu_ray_playlist_navigator_dialog.dart`, dan libbluray bindings mendukung input/settings tertentu. Aplikasi memakai libbluray untuk menandai main title dan memaparkan chooser playlist mpv opsional; ini bukan integrasi sumber/navigasi Blu-ray di GStreamer. Pembatalan chooser tidak memulai playback. Dukungan HDMV stream tidak sama dengan disc navigation/menu/BD-J. CLSID adalah N/A karena hanya COM/DirectShow Windows; chooser tidak menyediakan navigasi menu penuh per disc. Mode Blu-ray seamless/normal belum dipetakan. Ctrl+D tetap milik Developer Log, bukan shortcut DVD. Tes terarah, analisis, formatter, runner native, Linux release, dan `.deb` berhasil; uji Blu-ray fisik belum tersedia. | Pertahankan pembukaan disc dan binding Ctrl+D. Uji chooser, pilihan main-title dan fallback dengan disc nyata; lanjutkan opsi portable hanya jika ada backend API terverifikasi. Pisahkan dukungan HDMV demux dari source/navigation pipeline dan jangan mengklaim menu/BD-J atau mode seamless/normal tanpa bukti. | Sedang–tinggi | P2 |
| FTP/remote connection API dan layanan | `Open.pdf` pp. 9–12 | Sebagian; pilihan WinInet/FFmpeg API tidak berlaku persis di Linux | `remote_backend.dart` menggunakan stack Linux yang ada (curl/keyring dan rclone untuk dukungan terkait); test lokal HTTP/WebDAV ada. FTP/FTPS, provider S3/rclone, dan IPTV memerlukan validasi layanan tersendiri. | Pertahankan protokol melalui stack Linux; lakukan integrasi dengan server uji lokal/layanan yang disetujui, tanpa mengirim kredensial produksi. Jangan menambah selector WinInet/FFmpeg seolah-olah API tersebut tersedia di Linux. | Sedang | P2 |

**Klarifikasi teknis DVD/Blu-ray:** CLSID adalah identitas COM/DirectShow
Windows, bukan fitur Linux yang belum dipasang. `libbluray` menyediakan
kemampuan navigasi, playlist, menu, dan BD-J, tetapi aplikasi saat ini memakai
API daftar judulnya untuk memilih playlist dan menawarkan chooser playlist
mpv; ini belum menjadi navigator/menu disc penuh dan playback tetap diserahkan
ke backend. Dukungan HDMV
stream di GStreamer tidak otomatis menyediakan sumber disc, navigasi, menu,
atau BD-J. Karena itu GStreamer Blu-ray dinilai sebagai gap integrasi
source/navigation, bukan ketiadaan dukungan tipe stream; mode seamless/normal
tetap backend-specific.

### Status implementasi bertahap

Navigator targeted analysis, the hover-preview test, open/shortcut tests, and
the Linux release/`.deb` build now pass with Flutter 3.35.1. The full
`navigator_dialog_test.dart` suite stalls at the Pictures quick-location test
and requires follow-up; manual UI validation remains pending. The current
Screen Capture stage adds Linux-native live-stream controls without changing
still screenshots or PIP. Its targeted analysis/tests, synthetic GStreamer
pipeline, Linux release build, and `.deb` metadata checks pass; portal-based
Wayland/X11 testing remains pending. Keep following groups separate:
(1) Open Webcam/Analog TV/Digital TV; (2) Open DVD/Blu-ray; (3) Open
FTP/WebDAV/HTTP and remote providers. For hardware groups, validate devices
before claiming parity. Groups that only contain Windows APIs without Linux
counterparts remain excluded rather than becoming porting work.

Setelah setiap tahap, jalankan analisis statis dan tes terarah, build Linux
release, `./dist/build.sh deb`, periksa metadata `.deb`, laporkan bentrok
dependensi/API, perbarui tabel ini, dan berikan langkah uji manual. Tahap Screen
Capture tidak menambah paket apt: `gstreamer1.0-plugins-base` menyediakan
`videorate`, sedangkan `gstreamer1.0-plugins-bad` menyediakan `gaussianblur`;
keduanya sudah dinyatakan di control file. Verifikasi fisik Wayland/X11,
V4L2/audio, DVB/EPG/timeshift, dan disc harus dilaporkan sebagai pending bila
hardware/desktop pengujian tidak ada.

**Status:** Navigator sudah dipush sebelumnya pada `8c14f6c`. Screen Capture
Linux controls sudah diimplementasikan; `flutter analyze`, tes terarah, Linux
release build, `.deb` build, dan metadata package lolos. Tidak ada perubahan
dependensi apt aplikasi; pipeline memakai paket plugins-base dan plugins-bad
yang sudah tercantum di control file. Uji interaksi desktop portal dan uji
manual gambar/CPU masih pending. `./dist/build.sh deb` men-strip bundle build
dan membuat `build/deb_package`; paket hasil validasi tersedia di
`build/reinplayer_1.1.0_linux_amd64.deb`.

### Tools stage status — implemented

The Tools menu group already has its Linux implementation: the GTK/WebKitGTK
Browser, portal-based screenshot and live capture, preview-based area
selection, PNG PIP composition, live two-region PIP, and the Linux-adapted
Scenes navigator. The earlier Live PIP proposal is complete and must not be
treated as pending work.

No additional behavior should be invented from the Browser's empty Online
Subs Database or Scenes screenshots. Menu navigation, subtitle browsing, and
OpenSubtitles search already exist in their respective feature areas; duplicating
them as Browser tabs is not required to provide their behavior. The remaining
capture-window overlays, translucent-window controls, Windows hardware mode,
and branded filters depend on Windows APIs or semantics without a direct
cross-compositor Linux equivalent. FPS/smoothing settings apply only to live
screen capture, not still screenshots.

Focused capture-composition, settings-persistence, shortcut, and localization
tests plus static analysis and Linux release/`.deb` builds passed during the
Tools implementation. Manual interaction with desktop portals remains
outstanding; verify permissions, monitor bounds, capture areas, cursor mode,
live split/PIP, and X11/Wayland providers on a Debian/Ubuntu desktop. The
existing `.deb` already declares `libwebkit2gtk-4.1-0` and the GStreamer/
portal runtime packages required by these features; no further apt dependency
is identified for Tools.

### Video phases — portable portions implemented; VapourSynth mpv bridge added, visual validation remains

1. **Menu and existing color controls (P1, implemented):** Video menu now
   exposes the existing Control Panel, ±1 brightness/contrast/saturation/hue
   actions and a persisted disable/restore toggle. Q/W/E/R/T/Y/U/I/O defaults
   use the existing remappable shortcut preferences. Color controls remain
   enabled by default; disabling applies neutral values to the active backend
   while retaining the last configured values. Key-binding swaps distinguish
   modifier chords, so the existing Ctrl+W/Ctrl+Y/etc. actions remain intact.
   No apt runtime or Dart dependency was added. `libmpv-dev` (apt) is needed
   only by the Linux build host for CMake/pkg-config; the `.deb` continues to
   depend on `libmpv2`. Static analysis, focused tests and Linux release/deb
   builds pass.
2. **Decoded-frame capture (P1, implemented):** Tools > Capture Video Frame
   saves the decoded source frame as PNG using mpv's screenshot API or the
   latest GStreamer/VLC texture frame. It does not change the separate
   portal-based desktop screenshots, capture-region picker, or PIP composition.
   Static analysis and focused backend-controller tests pass; Linux release
   and `.deb` builds pass. Manual check: play a local video with each backend,
   invoke Tools > Capture Video Frame, and confirm the PNG in the configured
   output folder contains only the video frame; try before opening media and
   confirm an error is shown instead of a successful save.
3. **Portable geometry and deinterlacing (P2, partially implemented):**
   mpv and GStreamer support rotation/flip, aspect crop, 0–4096 custom pixel
   margins per edge, and deinterlacing through their respective filter APIs.
   mpv now also has optional post-decode resize conditions, target dimensions,
   and FFmpeg scaling methods. These do not resize the decoded hardware surface;
   GStreamer/VLC equivalents remain gaps. mpv also has persisted Pan & Scan
   viewport zoom and horizontal/vertical pan controls; these do not independently
   move a stereo eye, create HDMI frame-packing, or decode MVC. The subtitle-only
   bottom-margin option remains mpv-specific.
   SBS/TAB extraction parity and VLC geometry parity also remain gaps.
   Focused settings/backend tests, static analysis, FFmpeg crop-expression
   smoke tests, Linux release build and `.deb` packaging pass for these margin
   changes.
   Manually validate the overlay sinks and geometry on X11 and Wayland. Manual
   check: on mpv, open a local test clip, rotate/flip it, select a crop aspect,
   set nonzero margins and verify the image edges are removed; try extreme
   margins and confirm at least a 2-pixel image remains. Reset all margins to
   zero and verify the frame is restored. Repeat on GStreamer and confirm VLC
   does not claim unsupported geometry options. Bottom-margin percentage is
   limited to mpv and GStreamer. mpv's subtitle-only margin adds caption
   padding without cropping the video. Manually verify Pan & Scan on mpv by
   setting zoom and pan on a local clip, then reset all values and confirm the
   original viewport returns. The new persistence/clamping case passes in the
   35-test playback settings suite; Flutter analysis reports no issues, and
   the Linux release build and `.deb` packaging pass. No apt dependency was
   added. Desktop visual verification remains pending.
   Video > Texture Scaling Quality separately selects Flutter interpolation
   (backend default, nearest, low, medium, high); it does not change decoded
   frame dimensions and has no effect while a direct GL/Vulkan overlay sink is
   presenting instead of a Flutter texture. Persistence/mapping tests,
   analysis, Linux release build and `.deb` packaging pass; visual comparison
   remains a manual check. Compare visible edges while resizing the player
   using each option, then choose Backend default and verify the previous
   backend-specific rendering defaults return.
4. **Effects, GLSL and HDR (P2/P3, partially implemented):** GStreamer provides
   gamma and Gaussian blur/sharpen presets; mpv/libavfilter provides
   grayscale, invert, sharpen, denoise, and explicit CPU HDR-to-SDR tone
   mapping. GStreamer has built-in GLSL grayscale/invert shaders and supports
   an ordered, persisted user fragment stack that can be reloaded while
   playback is stopped. The pre-resize stack runs before display scaling; a
   separate post-resize stack runs after the resize caps filter. Fragments must
   match GStreamer's
   `glshader` interface and need a working GL context. On mpv, test manual HDR
   tone mapping on known HDR media, then separately enable **Auto-detect HDR
   and tone map** and check PQ/HLG-tagged and SDR clips. Detection uses reported
   transfer/signal-peak metadata, is opt-in, and may be limited by missing or
   incorrect source metadata. Manual mpv ICC display-profile selection is
   available; automatic profile detection remains unavailable. YCgCo
   conversion now requires supported source matrix/primaries/transfer/range
   metadata, and the tone-map nominal peak is configurable from 50 to 300 nits.
   HDR10+ ST 2094-40 is opt-in through libplacebo; the installed filter has no
   usable GPU device in this headless environment, so its runtime path needs
   desktop validation. Manually select a valid display `.icc`/`.icm` profile
   in Video > Color Adjustments, compare known color patches, clear it, and
   verify playback returns to the mpv default. No new apt dependency was
   added; final tests/build/package results are recorded below after validation.
5. **Video recording (P2, partially implemented):** mpv keeps its existing
   `stream-record` path by default. GStreamer/VLC use FFmpeg for local/URL
   sources and offer source stream-copy (default), MPEG-4 Part 2 at 2000 kb/s,
   or H.264 with libx264 at CRF 23; audio remains copied. An opt-in
   **Record audio only** mode uses FFmpeg source stream-copy on all backends,
   saves `.mka`, and can use hourly splits; stream-copy preserves the source
   codec without an encoder load, and audio-only output has no A/V sync
   requirement. This source path excludes video, filters, subtitles, and
   overlays and rejects device/disc inputs. The local media path begins at the
   current playback position; network sources begin where their stream
   permits. The FFmpeg segment muxer has no size boundary, and a local
   synthetic HLS run with a 30,000-byte target produced 517,564–576,220-byte
   segments. A rendered-output recorder cannot be shared across current
   backend APIs without recording the whole desktop. The focused
   `ffmpeg_stream_recorder_test.dart` suite passes (10 tests). Manual check:
   with local media containing audio, test
   audio-only start/stop on mpv, GStreamer, and VLC; verify `.mka` contains
   audio but no video using ffprobe. Confirm the legacy mpv mode still works
   and device/disc inputs fail explicitly. Hourly segment duration is fixed at
   60 minutes; FFmpeg arguments and short synthetic fixtures cover the segment
   muxer behavior without waiting an hour.
6. **Stereo/360° and script engines (P3, partially implemented):** GStreamer
   can extract one SBS/TAB eye as 2D; mpv/libavfilter supports stereo output
   modes and projects supported 360° formats with yaw/pitch and pointer drag.
   Unit tests cover stereo format mapping, explicit stereo metadata detection,
   360° graph construction, and conservative projection detection. Synthetic
   FFmpeg runs also execute representative `stereo3d` and `v360` graphs.
   These are headless checks, not visual verification. 360° auto-detection is
   an opt-in aspect-ratio heuristic, not metadata certainty. mpv's optional
   VapourSynth bridge can load selected `.vpy` scripts, with its documented
   streaming/frame-window limitations. It requires a compatible mpv build and
   user-installed VapourSynth runtime; it is not enabled for GStreamer/VLC.
7. **Linux presentation (P3, implemented but needs visual validation):**
   Video > GStreamer video output offers Flutter texture, `glimagesink`, and
   `vulkansink`; `gstreamer1.0-gl` is declared as an apt runtime dependency,
   while the existing `gstreamer1.0-plugins-bad` dependency supplies Vulkan.
   The native overlay path builds, but needs visual checks on X11 and Wayland,
   including controls, subtitles, resizing, fullscreen and capture. Exact
   VMR/EVR/Direct3D and NVIDIA 3D Vision parity is not available on Linux.

The sink choice adds the `.deb` runtime apt package `gstreamer1.0-gl` for
`glimagesink`; `vulkansink` is shipped by the existing `gstreamer1.0-plugins-bad`
dependency. Video recording reuses the already-declared `ffmpeg` apt package.
VapourSynth source and Linux installation guidance are available at
[`vapoursynth/vapoursynth`](https://github.com/vapoursynth/vapoursynth), but no
VapourSynth package is available in the configured Ubuntu 24.04 apt indexes.
The upstream optional Python-wheel install requires Python 3.12 or later and
running `vapoursynth config`; the app does not download or install scripts or
the runtime. The existing `.deb` also
declares `ffmpeg`, `libmpv2`, GStreamer runtime/plugins, and VLC;
`linux/CMakeLists.txt` and Linux CI declare native build headers separately.
Any further runtime dependency must be confirmed against Debian/Ubuntu before
adding it to package metadata.

#### `Video.pdf` — staged Linux work

The 105-page inventory is recorded in
[`inventory/Video.md`](inventory/Video.md). Source evidence shows that Video
already has substantial Linux support; the gaps below are residual behavior,
not a proposal to recreate working features.

| Stage | Menu group / remaining gap | Linux scope and compatibility constraints | Difficulty / priority |
|---:|---|---|---|
| 1 | Geometry and resizing parity | **Implemented:** GStreamer `videoscale`/capsfilter applies aspect-preserving resize after geometry; VLC chooses fitted callback dimensions. Both use persisted Never/Smaller/Larger/Always conditions and target dimensions. Resizer methods stay mpv-only. This changes decoded output dimensions, not decoder/hardware targets. | Medium–high / P2 |
| 2 | Pixel shaders and color/HDR | **Post-resize shader stage implemented:** GStreamer has independent ordered pre/post-resize stacks; the latter runs after `videoscale` and the output caps filter and is empty by default. mpv now also has a 50–300 nit CPU tone-map nominal peak (default 100), opt-in HDR10+ ST 2094-40 via libplacebo, and opt-in YCgCo conversion that requires supported source metadata. Automatic display-profile discovery and Windows renderer APIs remain unsupported; HDR10+ GPU initialization still needs desktop validation. No new apt dependency. | High / P3 |
| 3 | Capture and recording residuals | **Evaluated; no safe size-split implementation:** the FFmpeg segment muxer supports time/frame split points, while the HLS size option overshot a 30,000-byte target by 17–19× in a synthetic test. Do not ship it as a hard cap. A rendered-output recording path lacks a shared post-composition video/audio tap and must not capture unrelated desktop UI. Existing source-frame and clipboard paths remain unchanged. | High / P2 |
| 4 | 3D/360 and output validation | **Headless validation completed; no code change:** stereo/360 settings and graph tests pass, and representative FFmpeg `stereo3d`/`v360` graphs execute on synthetic frames. Actual mpv output, direct GStreamer sinks, and VapourSynth script processing still require a Debian/Ubuntu desktop and compatible runtime. Preserve current defaults; do not infer unknown media metadata. | Medium–high / P3 |
| 5 | Aspect and crop presets | **Implemented:** added 16:10, 1.85:1, and 2.35:1 crop ratios to mpv and GStreamer while retaining prior defaults and output behavior. Arbitrary frame-size/decoder-target presets and fullscreen stretch modes remain outside the Linux-supported scope. | Medium / P2 |
| 6 | Effect strength | **Implemented:** mpv's existing ordered software-effect stack has a persisted 0–200% strength control (default 100%) for adjustable sharpen/CAS, denoise, deblock, deband, and soften filters. Non-strength-adjustable effects retain their existing behavior. | Medium / P2 |
| 7 | Color/HDR residuals | **Implemented with limits:** see Stage 2 update above. YCgCo refuses absent/unsupported source metadata; HDR10+ needs a functional libplacebo GPU device. No new apt dependency. | High / P3 |
| — | Windows-specific renderer/output and filter APIs | Do not implement VMR/EVR, Direct3D-only controls, NVIDIA 3D Vision, shutter-glasses synchronization, or AviSynth Windows integration as Linux features. Existing Linux backends are functional alternatives, not exact API parity. | Not applicable |

**Stage 1 implementation and validation:** strict native C++ compilation with
`-Wall -Werror` passed. A GStreamer 1.24.2 smoke pipeline successfully scaled
non-square-pixel 720×576 input to 960×720 while retaining its 4:3 display
aspect. After restoring the official Flutter 3.35.1 SDK in `/tmp` and
verifying its published SHA256, targeted `flutter analyze --no-pub` on the
seven changed Dart files reported no issues and the focused
`native_playback_backend_controller_test.dart` and `playback_settings_test.dart`
suites passed (61 tests). `flutter build linux --release --no-pub` succeeded.
`./dist/build.sh deb` also succeeded; the new validation package is
`build/reinplayer_1.1.0_linux_amd64_validation.deb`, with package name
`reinplayer`, version `1.1.0`, and architecture `amd64`. Its runtime
dependencies match the existing Debian control metadata; no new apt dependency
or package conflict was introduced. The pre-existing
`build/reinplayer_1.1.0_linux_amd64.deb` was preserved. Desktop visual playback,
active resizing, and VLC next-open behavior remain manual checks; see
[`inventory/Video.md`](inventory/Video.md).

No runtime apt dependency was added. `videoscale` comes from the already-
declared `gstreamer1.0-plugins-base` package; VLC uses the already-declared
`libvlc5`. Native build headers are existing build-only apt packages
`libgstreamer-plugins-base1.0-dev` and `libvlc-dev`.

**Stage 2 implementation and validation:** GStreamer now supports separate
pre-resize and post-resize ordered shader stacks. The post-resize path is
inserted after `videoscale` and its capsfilter and remains empty by default.
The pre-existing shader stack and presets are unchanged. Targeted
`flutter analyze --no-pub` reported no issues and the focused native-backend
and playback-settings suites passed (63 tests). `flutter build linux --release
--no-pub` and `./dist/build.sh deb` succeeded. The final validation package
`build/reinplayer_1.1.0_linux_amd64_video_stage2_verified.deb` has the
existing `reinplayer` 1.1.0 amd64 metadata and exactly the same runtime
dependencies as the preserved package; no apt dependency was added. The
environment has no GStreamer inspection/launch CLI or active desktop display,
so visual GLSL compilation and output-order checks remain manual Debian/Ubuntu
tests. HDR/ICC behavior was not changed.

**Stage 3 evaluation and validation:** no code change was made because the
available FFmpeg segment muxer does not offer a hard byte-size boundary. Its
local help exposes time/frame split controls. In an eight-second synthetic
HLS run, a 30,000-byte `hls_segment_size` target with two-second segments
produced four files sized 517,564–576,220 bytes; the overshoot makes that option
unsuitable for a hard cap. The focused `ffmpeg_stream_recorder_test.dart` suite
passed (10 tests), confirming existing stream-copy, codec, audio-only, and
hourly-segment paths remain covered. No apt dependency or `.deb` metadata
change was needed; the Stage 2 release/package remains the current build because
this stage made no code changes. Rendered-output recording remains unsupported
without a shared decoded/composited video-and-audio tap. Desktop recording
behavior still needs manual validation.

**Stage 4 headless validation:** the focused settings and native-backend test
suites passed (63 tests), including stereo output mapping, explicit metadata
detection, 360° projection graphs/detection, and native sink routing.
Synthetic FFmpeg inputs successfully ran `stereo3d` to anaglyph and
column-interleaved outputs and `v360` from equirectangular to flat with
yaw/pitch. `flutter build linux --release --no-pub` also succeeded. No source
or package metadata changed in this stage, so the Stage 2 `.deb` remains the
latest packaged build; no new apt dependency is needed. This environment has
no active X11/Wayland display, `mpv` executable, or GStreamer inspection
utility, so it cannot verify actual stereo perception, 360° rendering,
GL/Vulkan sink presentation, GLSL execution, or VapourSynth script processing.
Those manual Debian/Ubuntu checks remain required before changing defaults or
claiming display-path support.

Stages 5–7 were implemented together after approval to complete all proposed
Linux-capable aspect, effect-strength, and color/HDR groups before testing.
They preserve defaults and do not add an apt dependency. Focused analysis and
tests, the Linux release build, and Debian packaging now pass; details follow.
Do not implement Windows-only APIs or claim exact parity.

**Stages 5–7 implementation and validation:** mpv and GStreamer now expose the
additional 16:10, 1.85:1, and 2.35:1 crop ratios. mpv's effect-stack dialog
persists a 0–200% global strength (100% default) for supported adjustable
filters. mpv also persists a 50–300-nit SDR nominal peak (100 default), an
opt-in libplacebo HDR10+ ST 2094-40 filter, and an opt-in YCgCo conversion
which requires supported source metadata. Targeted `flutter analyze --no-pub`
reported no issues; `native_playback_backend_controller_test.dart` and
`playback_settings_test.dart` passed. `flutter build linux --release --no-pub`
and `./dist/build.sh deb` succeeded. During metadata refresh, YCgCo now removes
a previously applied filter before reporting missing or unsupported source
metadata, preventing stale conversion when playback switches to a different
media item. The opt-in setting remains enabled and can apply again if later
media exposes supported metadata. The validation artifact
`build/reinplayer_1.1.0_linux_amd64_video_processing_validation.deb` has the
existing `reinplayer` 1.1.0 amd64 metadata and an unchanged runtime dependency
list; the original `build/reinplayer_1.1.0_linux_amd64.deb` was preserved.
No new apt dependency was added. The HDR10+ filter could not initialize a
usable GPU device in this headless environment, so its real output and
libplacebo behavior still require testing on a supported Debian/Ubuntu desktop.
YCgCo's generated graph was smoke-tested with explicit BT.709 metadata; missing
metadata correctly refuses conversion. The new nominal peak and dynamic HDR
output also need visual desktop validation.

Manual Stage 1 checks on Debian/Ubuntu:

1. With GStreamer, compare Never, Smaller, Larger, and Always against media on
   both sides of the target dimensions; verify display aspect ratio, crop,
   rotation, deinterlacing, subtitles, and output texture behavior. Include
   non-square pixel-aspect media and available GL/Vulkan sinks.
2. Repeat with VLC. Confirm resize changes take effect after opening the next
   media and that the UI explains this when playback is active.
3. Confirm Never is unchanged from prior playback and inspect CPU usage for
   high-resolution sources. These controls do not promise hardware/decode
   acceleration or a particular scaler kernel.

Manual Stage 2 checks on Debian/Ubuntu:

1. With GStreamer playback stopped, load two visibly distinct fragment shaders
   into the pre-resize stack and two into the post-resize stack. Confirm each
   stack can be independently reordered, saved, reloaded, and cleared.
2. Enable a resize target and use test shaders that visibly mark different
   image regions. Verify the pre-resize stack sees the source frame and the
   post-resize stack receives the resized output; test Never and Always and
   confirm each stage remains in the selected order.
3. Try a syntactically invalid shader and confirm the GStreamer error is
   reported instead of silently presenting a success state. Repeat on the
   Flutter texture and available GL/Vulkan sinks. This feature requires the
   installed GStreamer OpenGL shader plugin and a working GL context.
4. Confirm the default empty post-resize stack preserves prior playback.
   Retest existing mpv ICC/HDR options and the existing GStreamer color/effect
   controls. The new mpv controls are covered in the Stage 7 checks below.

Manual Stages 5–7 checks on Debian/Ubuntu:

1. On mpv and GStreamer, select 16:10, 1.85:1, and 2.35:1 crop ratios; confirm
   the expected crop, then restore Original. Ensure existing aspect choices
   and reset behavior are unchanged.
2. On mpv, test the effect stack at 0%, 100%, and 200%. Verify 100% matches
   prior output, 0% omits adjustable filters, and grayscale/invert/auto-levels/
   frame-doubling retain their existing behavior. Confirm the strength value
   persists after restarting the application.
3. With known HDR media on mpv, compare the SDR nominal peak at 50, 100, and
   300 nits. Test HDR10+ ST 2094-40 using a compatible libplacebo GPU device;
   ensure the UI reports GPU/filter initialization failures and CPU/dynamic
   tone-mapping modes are not active simultaneously.
4. Test YCgCo using media with supported matrix, primaries, transfer, and range
   metadata. Try an untagged/unsupported source and confirm conversion is
   refused with a visible error rather than guessed. Validate color output on
   an actual desktop; headless filter tests are not visual proof.

#### `Audio.pdf` — staged Linux work

The 67-page screenshot inventory is recorded in
[`inventory/Audio.md`](inventory/Audio.md). Source evidence shows that basic
track selection, a 10-band equalizer, backend output-device selection, system
volume, and mpv external audio already exist. The remaining PotPlayer menu is
much larger than one menu because pp. 33–67 are a Windows-oriented processing/
decoder configuration set.

| Stage | Menu group / remaining gap | Linux scope and compatibility constraints | Difficulty / priority |
|---:|---|---|---|
| A1 | Channel stream and volume basics | **Implemented for mpv:** Both/Left/Right/Swap channel modes are persisted and compose an FFmpeg `pan` graph. GStreamer/VLC remain explicitly unsupported rather than silently emulated. Existing player/system volume remains separate. | Medium / P1 |
| A2 | Audio sync and advanced volume | **Implemented for mpv:** bounded −5000–5000 ms `audio-delay` and 0–200% left/right balance are persisted. ReplayGain/pre-amplify/clipping are not guessed. | Medium–high / P2 |
| A3 | Output format, resample and channel layout | **Implemented for mpv:** same-as-input/mono/stereo/quad/5.1/7.1 and 32/44.1/48/96 kHz through `aformat`. Second output and pass-through are not implemented. | High / P2 |
| A4 | Audio effects and pitch | **Implemented for mpv:** stereo swap, approximate voice removal/emphasis, and 50–200% independent pitch through FFmpeg/rubberband. Existing playback-rate/stretch modes remain independent. | High / P2 |
| A5 | Audio recording | **Implemented:** Audio menu exposes start/stop audio-only recording and reuses the existing FFmpeg source recorder. It writes `.mka` and does not add Windows capture behavior. | Medium / P2 |
| A6 | Decoder/pass-through config | **Not implemented:** DirectSound, WASAPI, WaveOut, DMO, MFT, FFmpeg DLL names and Windows pass-through muxers have no Linux exact parity. Linux codec stacks remain backend-owned. | High / P3 |
| — | Built-in Windows transform filter | Exact PotPlayer Shift+X Windows transform/filter behavior has no Linux API. `loudnorm`, channel filters, pitch and EQ are alternatives, not exact parity. | Not applicable |

**Audio.pdf implementation and validation:** stages A1–A5 add Linux-capable
mpv controls and reuse existing FFmpeg source recording. Existing
track/EQ/output/system-volume behavior remains intact. GStreamer and VLC
channel/processing choices are intentionally unavailable, because no stable
cross-backend API was found for this implementation. Stage A6 remains an exact
Windows-API gap. Focused static analysis and Audio/playback tests pass, and
the Linux release build succeeds. No new apt dependency or `.deb` control
metadata change was introduced. Actual channel, sync, resample, filter, pitch,
and recording behavior remains dependent on the installed mpv/rubberband build
and must be manually validated on Debian/Ubuntu. Add no new package unless a
concrete runtime dependency is missing and has a verified apt candidate.

#### `Filters.pdf` — staged Linux work

The 145-page screenshot inventory is recorded in
[`inventory/Filters.md`](inventory/Filters.md). pp. 1–51 are menu, transform,
source/splitter and video-decoder priority views; pp. 52–85 are built-in video
decoder settings; pp. 86–91 are DirectShow compatibility information; pp. 92–
113 are audio-decoder priority; pp. 114–139 are built-in audio decoder/pass-
through settings; pp. 140–145 are information and add-filter/browser views.

| Stage | Menu group / remaining gap | Linux scope and compatibility constraints | Difficulty / priority |
|---:|---|---|---|
| F1 | Root Filters menu and custom mpv filters | **Implemented:** Linux root `Filters` menu with separate persisted custom mpv video/audio FFmpeg filter strings. Empty/default values leave playback unchanged; only mpv applies them. GStreamer/VLC report a backend limitation. Strings are single-line and bounded to 4096 characters. | Medium / P2 |
| F2 | Existing fixed filter presets | Keep the existing deinterlace, deblock, audio EQ, shader, VapourSynth and effects menus. Do not duplicate these as generic decoder/transform components. | Low / P1 |
| F3 | DirectShow/MFT/DMO/DLL decoder priority | Not implementable as exact Linux features. mpv/ffmpeg/GStreamer/VLC own demuxers and decoders; no DirectShow, DMO, MFT or Windows DLL selector is exposed. | High / P3 |
| F4 | D3D11/DXVA/WASAPI/DirectSound priority | Not implementable exact. mpv hardware decoding already provides the Linux safe-fallback alternative; GStreamer/VLC and PipeWire/ALSA remain backend-owned. | High / P3 |
| F5 | External filter risk and add-filter UI | Avoid arbitrary executable/plugin loading. A custom mpv filter graph is a safer bounded alternative, with syntax/availability errors surfaced; no shell execution or Windows `.ax/.dll` loading. | Medium / P2 |

**Filters.pdf implementation status:** stage F1 is implemented with bounded
custom graph strings, while F2 remains an integration pass over already-working
presets. F3–F4 remain explicit Windows gaps. F5 is constrained to mpv filter
syntax only and uses no plugin or executable discovery. Static analysis and
targeted tests/build passed. The validation `.deb` preserves the existing
runtime dependency list and no apt dependency was added.

### Subtitle capability status and validation

1. **Track and timing essentials (P1, implemented for Linux backends):** the
   Subtitles menu lists and selects tracks, disables subtitles, adjusts delay
   by 0.5 seconds in either direction, and resets it to zero on mpv,
   GStreamer, and VLC. Automatic selection and remote URL loading remain
   mpv-only; local external subtitle loading is also implemented for
   GStreamer/VLC. No new apt dependency was added.
2. **Loading preferences (P1/P2, implemented for mpv):** Subtitle Settings >
   Loading persists filename matching, preferred language codes, additional
   search folders, and an auto-reload toggle. Extra folders are appended to
   mpv's existing `sub-file-paths` setting, including paths with separators,
   and apply before the next media open. Auto-reload defaults off and watches
   only manually loaded external subtitle files (including combined SRT/VTT);
   it is debounced and stops when the user changes tracks or opens another
   media item. GStreamer/VLC controls stay gated. External subtitle codepage
   selection is mpv-only; watching mpv auto-discovered subtitle files remains
   a gap. No apt dependency was added; the existing `file_picker` package
   selects folders.
3. **Browser/editor and save (P2, partially implemented):** the Subtitles menu
   has a lossless editor for SRT, WebVTT, ASS, and SSA, plus a read-only cue
   browser that filters cues, seeks playback on selection, and tracks the cue
   under the current playback position. Browsing does not replace the active
   subtitle. The focused cue navigation tests, targeted analysis, Linux release
   build and `.deb` packaging pass. Manual seek/highlight checks remain
   necessary. Multiple-track browsing, per-cue sync tools, and saving embedded
   translations remain gaps; no apt dependency was added.
4. **Online subtitle search and accounts (P2, partially implemented):**
   OpenSubtitles title/language search, local media hash search, and
   authenticated download are available using the user's own API key and
   account; credentials are stored in the Linux keyring. Hash search computes
   only the first/last 64 KiB hash and file size, and sends those values plus
   the language only after an explicit button press. Remote URLs and undersized
   files are rejected. The focused hash/API tests, targeted analysis, Linux
   release build and `.deb` packaging pass. Upload, the complete Browser
   workflow, and other integrated providers remain unimplemented. Verify that
   the live hash query succeeds using a user's account because the official API
   documentation could not be accessed for confirmation. No apt dependency was
   added.
5. **Translation (P2, partially implemented):** Microsoft Translator, DeepL,
   Google Translate, LibreTranslate, LM Studio, Yandex Cloud, and a manual
   LibreTranslate-compatible endpoint are available for SRT, WebVTT, ASS, and
   SSA file translation. ASS/SSA format tokens are protected and validated
   before saving. Naver Papago is excluded because its Translation API ended
   service in 2024. Real-time/automatic subtitle translation remains absent.
6. **Transcription (P2, partially implemented):** ffmpeg extracts audio for
   user-configured whisper.cpp, a custom no-shell local CLI, or OpenAI Whisper
   with explicit upload consent. Whisper model/language choices and CPU/BLAS/
   Vulkan/CUDA executable profiles are available. Live transcription re-decodes
   local playback in chunks and synchronizes SRT cues through a Flutter overlay
   on all three backends. Audio stream selection is available for batch and
   live local-file transcription. Runtime/model installation, VAD/voice
   emphasis, automatic conditions, and generation remain absent.
7. **Validation:** final `flutter analyze`, eight focused test suites,
   `flutter build linux --release`, and `./dist/build.sh deb` passed. The
   resulting `reinplayer_1.1.0_linux_amd64.deb` reports the existing runtime
   dependency list; no new runtime apt package was added. Desktop/backend,
   real-account, and physical-hardware checks listed below remain manual and
   pending.

### Implementasi lanjutan Subtitles — kelompok Linux-capable selesai

Urutan ini hanya untuk gap yang belum ada atau masih sebagian. Fitur yang telah
berfungsi pada tiap kelompok harus dipertahankan, bukan ditulis ulang. Tiap
tahap tetap dipisah per kelompok menu. Fitur yang memerlukan API Windows,
API/provider online yang tidak terverifikasi, atau perilaku otomatis yang
mengirim metadata tanpa persetujuan tetap dicatat sebagai gap; aplikasi tidak
mengklaim seluruh UI PotPlayer tersedia di Linux.

| Tahap | Kelompok menu | Rencana terbatas dan gap utama | Kesulitan / prioritas |
|---:|---|---|---|
| 1 | Subtitle Style / Font Renderer | **Selesai:** pengaturan font mencakup bold/italic/underline/strikethrough dan letter spacing; shortcut remappable untuk bold dan ukuran font. Default baru mempertahankan tampilan yang ada. Renderer Windows tidak ditiru. | Sedang / P1 |
| 2 | Subtitle Sync, Language/Other, dan auto-loading | **Diimplementasikan:** pilihan codepage eksternal mpv (default `auto`), pilihan sync ±0.5/±5/±50 dtk tanpa mengubah shortcut ±0.5, pemuatan subtitle lokal untuk GStreamer/VLC, dan siklus track lintas backend dengan pintasan remappable `Alt+L`. `sub-auto`/`slang`/folder/watcher yang ada dipertahankan. Prioritas kelas track, auto-discovered watcher, dan preferensi codepage pada backend lain tidak didukung dengan API semantik setara. | Sedang / P1 |
| 3 | Subtitle Processing Settings dan Stereo 3D Subtitle | **Dievaluasi:** background opaque sudah terwakili oleh style Flutter; renderer GDI/DirectWrite, TV-OUT, VMR/EVR, subtitle 3D/depth, fade/smoothing VMR/EVR, serta kontrol animasi ASS tidak punya padanan UI/backend lintas-platform yang dapat diklaim. Pertahankan output existing tanpa opsi palsu. | Tinggi / P2 |
| 4 | Browse/Edit/Sync Subtitles dan Subtitle Saving | **Diimplementasikan:** editor lossless SRT/WebVTT/ASS/SSA menambahkan shift semua cue dengan offset milidetik bertanda dan validasi atomik; menu menyalin teks cue yang terlihat pada mpv. Browser tetap read-only; multi-track browser, cue-to-playback sync, dan save embedded translation masih tidak didukung. | Sedang / P2 |
| 5 | Subtitle Searching | Pencarian/download OpenSubtitles dan keyring dipertahankan; hash tetap opt-in dan tidak mengirim media. Uploader dan provider otomatis tidak dibuat: dokumentasi API upload resmi tidak terverifikasi, layanan screenshot lain tak dapat diverifikasi, dan auto-search nama file akan mengirim metadata tanpa persetujuan granular. | Tinggi / P2 |
| 6 | Subtitle Translation | **Diimplementasikan:** terjemahan file opt-in mencakup ASS/SSA dengan proteksi/tag-check untuk blok format dan line breaks. Jika provider mengubah atau mengurutkan token, file tidak ditulis. Auto translation/placement tidak punya alur sumber/overlay setara; Papago API dihentikan. | Sedang / P2 |
| 7 | Create subtitles from audio | **Diimplementasikan:** ffprobe memilih audio stream; file transcription default tetap pemilihan otomatis FFmpeg, dan track tertentu dapat dipilih. VAD/voice-emphasis engine-specific, bukan standar `whisper.cpp` lintas versi; model/engine tetap disediakan pengguna. | Sedang / P2 |
| 8 | Create subtitles from audio (Real-time) | **Diimplementasikan:** pilihan stream audio dipakai pada ekstraksi chunk real-time (default tetap stream pertama), dengan validasi bahwa stream ada. Tetap hanya decode file lokal, bukan desktop loopback/PCM tap; auto-start condition, model download, dan VAD tidak diaktifkan otomatis. | Sedang / P2 |

Tidak ada dependensi runtime apt baru yang ditambahkan. `ffprobe` untuk
memilih stream audio disediakan paket apt `ffmpeg` yang sudah diwajibkan
`.deb`; pemuatan lokal memakai API GStreamer/libVLC yang sudah menjadi
dependensi. Paket build host seperti `libvlc-dev` dan
`libgstreamer1.0-dev` bukan dependensi runtime paket. whisper.cpp, model
Whisper, akun/provider online, dan kredensial tetap disediakan/dipilih
pengguna; tidak diunduh atau dipasang otomatis. Tidak ditemukan konflik apt
baru dalam perubahan ini.

#### Hasil Tahap 1 — Subtitle Style / Font Renderer

Subtitle Style menambahkan toggle Bold, Italic, Underline, Strikethrough, dan
pengaturan Letter spacing (-2 hingga 8 piksel logis) di tab Font. Nilai baru
disimpan bersama model subtitle yang ada; data tersimpan lama memakai false/0
sehingga tampilan sebelumnya tidak berubah. Pintasan default yang dapat
di-remap: `Alt+B`, `Alt+PageUp`, dan `Alt+PageDown`; font size naik/turun satu
poin dan tetap dibatasi rentang 8–72 yang sudah ada. Style diterapkan ke
subtitle mpv dan overlay transkripsi langsung; subtitle native GStreamer/VLC
tidak dijanjikan akan mengadopsi style Flutter. Pemilihan GDI/DirectWrite/
FreeType renderer, X/Y scale, line spacing, dan API TV-OUT/VMR/EVR tetap di
luar scope karena tidak setara dengan jalur render Linux yang digunakan.

Tidak ada dependensi runtime atau paket apt baru pada `.deb`. Untuk validasi
di lingkungan ini dipasang paket build host: `build-essential`, `ninja-build`,
`libgtk-3-dev`, `libmpv-dev`, `libgstreamer1.0-dev`,
`libgstreamer-plugins-base1.0-dev`, `libvlc-dev`,
`libgdk-pixbuf-2.0-dev`, `libwebkit2gtk-4.1-dev`, dan `libbluray-dev`.
Paket tersebut adalah header/toolchain build Linux, bukan dependensi fitur
runtime baru yang ditambahkan ke metadata `.deb`; tidak ada bentrok paket yang
ditemukan. SDK Flutter 3.35.1 sesuai `.fvmrc` dipakai dari `/tmp`, tanpa
mengubah manifest atau lockfile.

Validasi Tahap 1: `flutter analyze` pada file yang diubah lulus; dua suite
terarah (`subtitle_settings_test.dart` dan `open_shortcuts_test.dart`) lulus
dengan 22 test; `flutter build linux --release` dan `./dist/build.sh deb`
berhasil menghasilkan `build/reinplayer_1.1.0_linux_amd64.deb`.

Langkah uji manual di Debian/Ubuntu:

1. Buka **Subtitles > Subtitle Settings > Font**; ubah Bold, Italic,
   Underline, Strikethrough, dan Letter spacing. Periksa pratinjau berubah,
   tutup/buka lagi dialog, dan pastikan nilai tetap tersimpan.
2. Putar file lokal dengan subtitle eksternal pada backend mpv. Uji
   `Alt+B`, `Alt+PageUp`, dan `Alt+PageDown`; pastikan bold toggle, ukuran
   berubah satu poin per tekan, serta berhenti di batas 8/72.
3. Remap ketiga shortcut melalui Keyboard Bindings; pastikan binding baru
   bekerja dan `Ctrl+Alt+B` (video bottom margin) tetap tidak berubah.
4. Putar media dengan subtitle pada GStreamer/VLC dan pastikan kontrol style
   tidak menimbulkan error; catat bahwa rendering subtitle backend-native
   mungkin tidak memakai style Flutter. Coba transkripsi real-time bila
   tersedia dan pastikan overlay mengikuti style yang sama.

#### Hasil implementasi lanjutan — kelompok Linux-capable

Perubahan lanjutan menambahkan codepage eksternal mpv dengan default `auto`,
pilihan sync ±0.5/±5/±50 detik tanpa mengubah langkah ±0.5 pada shortcut yang
ada, pemuatan file subtitle lokal melalui GStreamer `suburi` dan libVLC
`add_slave`, serta reload file lokal pada backend native. Subtitle URL,
auto-load, extra search folders, codepage yang dapat dipilih, dan watcher
tetap mpv-only. Pemilihan prioritas external-vs-embedded tidak ditambahkan
karena backend yang ada tidak memaparkan klasifikasi track yang seragam.

Subtitle Editor dapat menggeser seluruh cue dengan offset milidetik bertanda.
Perubahan divalidasi untuk seluruh dokumen sebelum diterapkan; bila ada start
negatif atau end sebelum start, tidak satu pun cue berubah. Menu Subtitles
menyalin teks cue yang terlihat pada mpv; native GStreamer/VLC tidak
menyediakan teks cue aktif melalui jembatan aplikasi.

Terjemahan file sekarang menerima SRT, WebVTT, ASS, dan SSA. Untuk ASS/SSA,
override blocks dan escape baris diproteksi menggunakan token yang harus
dipertahankan dan tetap berurutan; file tidak disimpan bila respons provider
mengubah token tersebut. Terjemahan tetap opt-in dan tidak otomatis mengirim
file ke provider. Transkripsi file mempertahankan pemilihan audio FFmpeg
otomatis sebagai default serta dapat memilih stream hasil `ffprobe`;
real-time mempertahankan stream pertama sebagai default dan juga menerima
pilihan stream tertentu.

OpenSubtitles uploader, auto-search, provider pihak ketiga pada screenshot,
serta transkripsi VAD/voice-emphasis tidak ditambahkan. API upload resmi tidak
dapat diverifikasi; site/provider screenshot tidak memiliki API yang dapat
dipastikan aktif. Auto-search judul/hash akan mengirim data lokal dan karena
itu memerlukan alur persetujuan/privasi khusus. VAD bergantung pada opsi/model
engine yang berbeda antar build whisper.cpp. Renderer GDI/DirectWrite,
TV-OUT/VMR/EVR, output under-video, sync/priority kelas track, fade/smoothing
Windows, stereo subtitle/depth, dan animasi renderer tetap tidak diklaim
sebagai kemampuan Linux yang setara.

Tidak ada paket apt runtime baru. Paket apt `ffmpeg` yang sudah diwajibkan
`.deb` menyediakan `ffprobe`; API pemuatan subtitle memakai GStreamer/libVLC
yang telah menjadi dependency paket. Paket apt build host `libvlc-dev` dan
`libgstreamer1.0-dev` diperlukan untuk kompilasi Linux, bukan sebagai runtime
dependency tambahan. Tidak ada konflik dependency baru yang diketahui.

Langkah uji manual Debian/Ubuntu setelah final build:

1. Putar video lokal secara bergantian memakai mpv, GStreamer, dan VLC. Tambah
   file SRT dan ASS/SSA lokal; pastikan track muncul/aktif, dapat diganti dan
   dinonaktifkan. Uji reload setelah mengubah file. Remote subtitle tetap uji
   hanya pada mpv.
2. Pada mpv, pilih **Subtitles > Subtitle Settings > Loading**, pilih codepage
   UTF-8/Windows-1252 lalu buka ulang file subtitle ber-encoding yang sesuai.
   Uji `Auto` dan pastikan pilihan tersimpan setelah dialog ditutup.
3. Pada menu **Subtitle Sync**, uji ±0.5, ±5, ±50 detik dan Reset; pastikan
   tombol/shortcut lama masih menggeser ±0.5 detik.
4. Buka subtitle pada **Subtitle Editor**, geser semua cue +500 ms, simpan ke
   file baru, dan periksa timing/metadata. Lalu uji offset negatif yang akan
   membuat start negatif; harus menolak seluruh operasi tanpa perubahan parsial.
5. Saat cue mpv terlihat, pilih **Copy current subtitle to clipboard** dan
   tempelkan ke teks; uji tanpa cue terlihat serta di backend native untuk
   memastikan pesan batas capability ditampilkan.
6. Terjemahkan file SRT/VTT dan ASS/SSA melalui provider yang dipilih eksplisit.
   Pastikan timing/metadata serta ASS tag/line break bertahan. Bila mock/provider
   mengubah placeholder ASS, pastikan aplikasi gagal sebelum membuat file hasil.
7. Pada Transcribe Audio, tekan Inspect audio streams untuk file dengan beberapa
   bahasa/track, pilih masing-masing track lalu transkripsikan. Uji Automatic
   dan real-time; default batch tetap pilihan FFmpeg otomatis, default live
   tetap stream pertama. `ffprobe` harus menghasilkan metadata track, bukan
   mengirim file ke jaringan.
8. Uji OpenSubtitles hash search hanya setelah tindakan eksplisit; pastikan
   request membawa hash/ukuran/bahasa, bukan bytes media. Uploader/provider
   otomatis tidak tersedia.

## Manual verification — Album/Favorites

1. Buka **Album/Favorites > Edit Favorites...** dan pastikan daftar kosong/staging
   dimulai dari daftar tersimpan. Cancel tanpa OK harus meninggalkan data lama.
2. Pilih **Add file(s)...**, coba setiap filter All supported, Video, Audio,
   Playlist, dan All files. Pastikan pilihan ganda bekerja dan file yang tidak
   didukung tidak ikut masuk untuk filter selain All files.
3. Pilih **Add folder...**, pastikan folder menjadi favorite bertipe folder
   dengan basename sebagai title. Pilih Cancel dan pastikan tidak ada entry.
4. Pilih **Add URL...**, isi URL, pilih Recent atau File URL, lalu uji open
   file location, delete selected, dan clear all. Pastikan pilihan URL tidak
   membuka pemutar saat ditambahkan.
5. Aktifkan/deaktifkan Store only entered, remember history, dan clipboard
   paste; tutup dan buka ulang dialog untuk memvalidasi persistensi setting.
6. Aktifkan **Process subtitles**, tambahkan URL `.srt/.vtt/.ass/.ssa`, tekan
   **Play** pada favorite tersebut, dan pastikan subtitle dimuat sebagai mode
   mpv-only. URL media normal harus tetap dimainkan sebagai media.
7. Uji Delete, Edit, Up/Down, Add to playlist, dan Play untuk file, folder,
   dan URL. Pastikan duplicate location/type tidak ditambahkan dua kali.

## Manual verification — Tools implementation

The current environment has no interactive desktop session, so these checks
remain for a Debian/Ubuntu desktop:

1. Install the `.deb` on Ubuntu 24.04/26.04 and confirm apt resolves
   `libwebkit2gtk-4.1-0`; launch Rein Player and press F9. Open an HTTPS page,
   use back/forward/reload, add a tab, close a tab, and confirm non-HTTP(S)
   navigation is rejected. Verify the browser is internal to Rein Player and
   not launched in the external system browser.
2. Press Ctrl+Alt+F5, choose each **Select from screen** control, drag a
   rectangle in the captured screenshot preview, and confirm the saved pixel
   coordinates update. Cancel selection once and confirm existing settings
   remain unchanged. Repeat under both X11 and Wayland portal implementations.
3. Enable PIP and configure two non-overlapping screen regions. Use Ctrl+Alt+F3
   and F4 to select the primary region without taking a screenshot; confirm
   the menu indicates the selected primary. **Capture PIP Screenshot** should
   use that selection and save the composition to the configured directory.
   Confirm size/position sliders affect the secondary region.
4. Confirm the existing full-screen and configured-area portal captures still
   work, including cancellation/error handling. Verify F9 and Ctrl+Alt+F1–F5
   can be remapped and do not trigger while editing text.
5. Debian 12/Ubuntu 22.04 builds using WebKitGTK ABI 4.0 should declare
   `libwebkit2gtk-4.0-37` and use the `_webkit4.0` package suffix. The CI
   release path targets ABI 4.1.

## Manual verification — Control Panel (stage 1)

1. On a Debian/Ubuntu desktop, press **F7** and open the Control Panel from
   both menu entries. Confirm all four tabs appear and the dedicated Audio,
   Video, and Subtitle menu actions still work unchanged.
2. In **Video**, adjust brightness, contrast, saturation, and hue; close and
   reopen the panel, verify the existing values remain, then use Reset.
3. In **Audio**, select an available audio track and adjust volume. Confirm
   unavailable/backend-specific controls are not presented as working.
4. In **Subtitle**, select a track, toggle visibility, try sync/reset, and
   open the existing subtitle settings. Check earlier/later/reset behavior on
   mpv, GStreamer, and VLC without changing unrelated subtitle settings.
5. In **Playback**, seek, change speed, and open/use the existing A-B segment
   editor. Confirm actions affect the current media and do not reset unrelated
   playback settings.
6. In Keyboard Preferences, remap **Open Control Panel** from F7, verify the
   new key opens the panel and both menu entries show the remapped binding,
   then restore F7. Confirm a key press does not open a second panel while a
   dialog is already open.

Validation on Flutter 3.35.1 passed: `flutter analyze` reports no issues, the
full Flutter test suite passes (284 tests), and `flutter build linux --release`
completes. `./dist/build.sh deb` produced
`build/reinplayer_1.1.0_linux_amd64.deb`; `dpkg-deb --info` confirms amd64 and
the existing runtime dependency list. No direct apt dependency or dependency
manifest was added. Tests emit non-fatal host warnings about the optional
`media_kit_native_event_loop` package and missing PipeWire client config.
Desktop GUI checks and verification against a real PotPlayer-exported PBF
remain outstanding.

## Manual verification — keyframes and section repeat

1. On Linux, open a local video with identifiable keyframes, then use Playback
   > Jump > Previous/Next keyframe and Navigator > Scenes > Keyframes. Confirm
   that the list is ordered, selecting a row seeks, and all three backends
   (mpv, GStreamer, VLC) seek to the selected timestamps.
2. Try a network URL and a local file with no video stream. Confirm the app
   reports that local keyframe indexing is unavailable or that no keyframes
   were found, rather than silently seeking by a guessed interval.
3. Under Playback > A-B Loop Segments > Repeat subtitle cue, load SRT, WebVTT,
   ASS, and SSA files. Check current/previous/next cue behavior at cue
   boundaries and verify the loop stops when another media item opens.
4. Create at least three A-B segments and check current/previous/next marked
   section repeat on mpv, GStreamer, and VLC. Confirm a running general A-B
   loop is stopped before section repeat begins and the Stop section repeat
   action ends it.
5. In Playback Settings, set finite counts, delays, and positive/negative
   shifts independently for subtitle and marked sections. Confirm count 0 is
   unlimited, count includes the initial play, enabled delay pauses at the
   section end, and finite advance moves to the next section only when enabled.
6. Confirm ordinary A-B loop, PBF import/export, and existing mpv frame-step
   behavior are unchanged.

## Manual verification — Preferences

1. On Linux, press **F5** and choose **Preferences** from the main menu;
   confirm both open the hub. Confirm **Ctrl+F5** still cycles aspect-ratio
   mode and does not open Preferences.
2. Visit each section and open its linked dialog; close the child dialog and
   confirm the Preferences hub remains available. Confirm Linux Devices is
   shown on Linux and its media-input, DVB, and disc dialogs report unavailable
   hardware/support without claiming Windows device integration.
3. Change language, double-click action, default open action, playback backend,
   and stay-on-top mode in General. Reopen Preferences and restart the app to
   confirm values persist and existing menu behavior reflects them. Changing
   the playback backend should retain the existing stop-and-switch behavior.
4. In Keyboard Bindings, remap Open Preferences, verify the remapped key opens
   the hub, and confirm the original F5 behavior returns after reset. Type in
   a text field and verify F5 does not steal input.

## Manual verification — Navigate, Open, and languages

1. On a Debian/Ubuntu desktop, launch Rein Player and switch between English
   (US) and Bahasa Indonesia in Preferences. Confirm that these are the only
   offered language choices and that Navigator/Open labels follow the selection.
2. Press **F3** or choose **Navigate** from the main menu. Confirm that File,
   Album, URL, and Menu Navigator sections are available.
3. In File Navigator, browse into a folder, return to its parent, search for a
   media filename, and confirm unsupported files are filtered. Open a file and
   use the playlist-add action.
4. In Album Navigator, select a configured album and verify its items appear.
   In URL Navigator, enter a valid media URL or select a saved remote/playlist
   entry. In Menu Navigator, expand a submenu and verify actions still invoke
   the corresponding player menu behavior.
5. From Open, use **Open File(s)** to select an audio file and a supported M3U,
   M3U8, or PLS playlist. Confirm the first media item starts and the remaining
   selected/playlist entries are queued. Verify **Ctrl+O**, **Ctrl+U**, **F2**,
   **Ctrl+V**, and **Ctrl+Y**; when a text field is focused, Ctrl+V must paste
   instead of opening the global clipboard action. With media active, Ctrl+Y
   restarts it; after Stop/Close Playback, Ctrl+Y reopens the most recently
   successfully loaded item. After restarting the app, verify Ctrl+Y reopens
   the last successfully loaded local path; verify URL/scheme sources are not
   persisted as a fallback.
6. Use **Open FTP/WebDAV/HTTP** or **Alt+F12** to configure a test server.
   Verify protocol/SSL port defaults, credentials handling, HTTP media/folder
   listing, WebDAV `PROPFIND`, and that the connection appears in Album
   Navigator. If available, test FTP and FTPS authentication and passive/active
   modes separately. Do not enter production credentials for a test.
7. With a video containing multiple subtitle tracks, select mpv, GStreamer,
   and VLC in turn. Open **Subtitles > Subtitle Track**, confirm tracks appear
   and the current one is marked, select another, then disable subtitles.
   **Automatic** should be available on mpv only. On each backend, open
   **Subtitles > Subtitle Sync**, verify earlier/later each changes delay by
   0.5 seconds, and reset it to zero. Then load a subtitle with **Alt+O**,
   change its file contents, and invoke **Reload Subtitle** / **Ctrl+Alt+Y**;
   external subtitle loading remains mpv-only. With mpv selected, turn on
   **Reload selected subtitle when changed**, load a subtitle with **Alt+O**,
   edit/save it externally (including an atomic-save editor), and confirm the
   current track updates after the debounce. Turn the option off and repeat;
   no automatic update should occur. Open another media item and confirm
   changes to the previously loaded file no longer affect playback.
8. In **Subtitles > Subtitle Settings > Loading**, test Disabled, Exact
   filename, Similar filename, and All subtitles matching. Enter a preferred
   language order such as `eng,en,ja`, save, and reopen media with multiple
   subtitle tracks to confirm the language preference is applied. Confirm an
   empty language field restores automatic selection, invalid codes show an
   error, and options are disabled with the GStreamer/VLC backend. Add a
   directory containing a subtitle matching a test video's filename; confirm
   mpv discovers it on the next open without losing directories already
   configured in mpv.
9. Use **Open Screen Capture**/**Ctrl+S** and verify a screenshot is written
   to the configured output folder. Ctrl+S should not shuffle the playlist;
   the unmodified shuffle shortcut should continue to work.
10. In Open, change File Type Filter through All supported, Video, Audio,
   Playlist, and All files. Press F12 after selecting each Default Open Action
   and confirm the corresponding UI opens. Verify folder selection offers
   Include subfolders and queues supported nested media when checked.
11. Open the URL dialog, verify recent/file URL lists, history persistence,
    clipboard prefill, delete-selected and clear-all history actions, and local
    file location. Delete one selected URL and confirm the others remain; then
    clear history. Confirm URLs with embedded credentials are not retained in
    history. Confirm playlist-loaded URLs do not enter history.
12. With mpv selected, combine at least two SRT/WebVTT/ASS/SSA files and
    reload them. Confirm cues are time-sorted and ASS/SSA inline override
    styling is dropped in the resulting SRT text.
13. In **Subtitles > Subtitle Editor**, open an SRT and a WebVTT file, edit
    cue text/timing, add and delete cues, Save, and Save As. Repeat with ASS
    and SSA files containing custom event fields. Confirm metadata, cue IDs,
    timestamp style, and ASS/SSA fields remain unchanged when untouched, and
    invalid/reversed times block saving. Make unsaved edits, then try opening
    another file and closing the editor; verify the discard confirmation.
    In **Subtitles > Subtitle Browser**, open an SRT/WebVTT/ASS/SSA file,
    search for a cue, select it, and confirm playback seeks to its start.
    Verify the currently active cue follows playback and that browsing does
    not replace the active subtitle track.
    In **Subtitles > Cycle Subtitle**, verify `Alt+L` cycles through available
    tracks and disabled subtitles, wraps to the beginning, and uses the
    remapped key when changed in Keyboard Bindings.
14. Open **Subtitles > Search OpenSubtitles**, save a personal API key and
    account credentials in API Settings, search a title using a three-letter
    language code, download a result, and confirm the file is saved and loaded
    on mpv. Then use **Search the current local file by hash** with a local
    media file larger than 128 KiB; confirm results appear and playback remains
    unchanged. Verify the action rejects remote sources and small files, and
    the UI states that only hash, size, and language are sent. Also verify
    missing credentials, invalid language codes, API failures, and unsupported
    download formats show an error. Upload remains unimplemented.
15. Open **Subtitles > Translate subtitle file**, select each configured
    provider against a non-production test subtitle, and verify only cue text
    changes while timing and file metadata remain unchanged. Test a local
    LibreTranslate-compatible or LM Studio endpoint, verify remote providers
    require credentials, and confirm Naver Papago is reported unavailable.
    Verify the translated output is a separately saved SRT/VTT file.
16. Open **Subtitles > Create subtitles from audio**, choose a short local
    media file, choose a Whisper model/language, and configure a matching
    whisper.cpp executable. Test CPU/BLAS/Vulkan/CUDA only with binaries built
    for those backends. Then repeat with a custom CLI template and verify
    `{language}` substitution, no-shell argument handling, and saved SRT.
    Test OpenAI only with explicit upload consent, a user API key, and a
    non-sensitive test clip.
17. For real-time transcription, play a short local file with an audio track
    and start the session at a known position. Verify timed captions appear
    over mpv, GStreamer, and VLC; pause/resume, seek forward/back, and confirm
    the cues follow playback without duplicating overlap text. Stop and save
    the generated SRT; try media with no audio, an unsupported model/language
    pair, and a media change during processing. Note that only the first audio
    stream is used and processing may lag or consume substantial resources.
18. With a Linux webcam, test Open Webcam/Video Device with each available
    backend and check device permissions. If a V4L2 analog tuner is present,
    confirm the app detects its driver, opens its controls, displays the
    driver's menu choices as dropdowns, and applies a supported frequency or
    menu setting. Open Device Settings and compare available format, size, and
    frame-rate choices with `v4l2-ctl --list-formats-ext`; apply a supported
    mode and confirm a read-only control is not offered for editing. Open
    Screen Capture and verify that it saves a PNG; test Live Screen Capture
    separately through the ScreenCast portal. In Screen Capture Settings, set
    the live frame-rate cap to 1, 30, and 60 FPS and confirm the stream remains
    responsive; toggle GStreamer Gaussian smoothing and compare CPU use and
    image output. Confirm these options do not affect still screenshots or
    screenshot PIP PNGs.
    Configure two saved areas on one monitor, open Tools > Open Live PIP
    Capture, and select that monitor in the portal. Verify both live crops,
    primary-area switching, size/position changes, and Stop. Try areas on
    different monitors and confirm the native backend reports an explicit
    error; cancel the portal and confirm prior media is restored. Then verify
    regular Live Screen Capture and screenshot/PIP PNG behavior remain intact.
    Live PIP uses the configured frame-rate cap and smoothing setting.
19. With a supported DVB adapter, choose an installed or custom scan table,
    scan for services, select a saved channel, and confirm GStreamer playback.
    DVB tables, signal, services, and EIT availability are region- and
    hardware-dependent. Open Program Guide, wait for broadcast EIT events,
    seek in the 2 GiB/60-minute rolling buffer, and confirm the saved playback
    backend remains unchanged. If transmitted, verify content codes and
    parental ratings appear in Program Guide. Check old segments are pruned;
    no DVB tuner or GStreamer HLS demuxer is available in CI.
20. Try DVD/Blu-ray drives and VIDEO_TS/BDMV folders or IFO/MPLS files only
    with backend support present. Confirm DVD playback separately on GStreamer,
    mpv, and VLC. With mpv, select a numeric MPLS file such as 00001.mpls and
    confirm the chosen playlist is played; with VLC, confirm the prior default
    title behavior remains. Set the Blu-ray minimum playlist duration to 180
    seconds and confirm the eligible main title is selected when reported,
    otherwise the longest eligible playlist. Enable Select the Blu-ray main
    playlist directly (mpv) with minimum duration 0 and verify the same policy; enable
    the per-disc playlist chooser, select a displayed MPLS and verify mpv opens
    that ID, then reopen and cancel to confirm playback does not start. Disable
    both options and confirm previous automatic title behavior returns. This
    chooser is mpv-only and does not provide menu/BD-J navigation.
    Confirm Ctrl+D still opens the developer log and DVD remains available
    through its menu item. Test DVD/Blu-ray Settings with an
    mpv-playable disc and a preferred audio code, then clear the setting and
    verify ordinary media retains its previous mpv language preference. VLC
    and GStreamer ignore this mpv-specific preference. No such hardware is
    available in CI.
21. Use Open Remote Storage to connect to a test FTP service in passive mode
    and active mode, and to test HTTP/WebDAV/S3 or a configured rclone remote.
    Confirm a failed root listing leaves the dialog open and does not create an
    album; successful listing saves the remote and then opens its Navigator.
    Verify opening a media object and that the S3 secret key is stored in the
    Linux keyring, not in saved album data. Confirm the `.deb` installs the
    `rclone` apt dependency. FTPS and S3/rclone provider validation requires
    an approved test service.
22. Use Open IPTV with a test M3U/M3U8 URL and local file; verify group filters,
    channel playback, and current/next XMLTV data. Test Xtream live channels
    with a test account; verify credentials are absent from URL history and
    persisted media locations. Confirm playback against a user-approved test
    provider and compatible backend; provider services/codecs vary, so use
    test accounts only. No live provider endpoint is available in CI.

## Manual verification — Playlist sorting, search, and selection

1. Open a local folder/playlist with numbered filenames, subfolders, and media
   of different extensions. Use the playlist header sort menu to choose Name,
   Extension, Duration, File size, and Modified date. Confirm folders remain
   first, available metadata sorts in the chosen direction, and items with
   unavailable duration or filesystem metadata appear after known values.
2. Toggle the direction control and confirm the selected criterion reverses.
   Choose Random and confirm the order changes while the direction control is
   disabled. Confirm the current playing item remains selected after a sort.
3. Switch albums or reload the folder and verify that sorting affected only
   the visible in-memory listing: it did not rename, move, or delete files, and
   no custom playback order was written to album storage. Repeat with a
   read-only external/remote listing; unsupported remote size/date metadata
   must fall back after known values without changing the source.
4. Open the search control and enter mixed-case fragments from a displayed
   filename and from a path. Confirm matches update immediately, an empty
   query restores the full listing, and searching does not change the source
   list. With a search active, use playlist keyboard navigation and confirm it
   moves only among visible matches; typing in the field must not trigger
   player shortcuts.
5. Enable selection mode, click several visible items, and verify the selected
   count. Use Select all visible and Invert visible selection with an active
   search; hidden entries must not be added by those actions. Press **Delete**
   and confirm only selected entries are removed from the current listing;
   underlying files remain and reloading restores the source entries.
6. With duplicate locations in an external playlist or temporary list, choose
   Remove duplicate entries. Confirm the first occurrence stays, later
   occurrences disappear only from the current view, and the underlying files
   and playlist source remain unchanged.
7. With a temporary list containing one existing local path, one missing local
   path, and one remote URL, choose Remove unavailable local items. Confirm only
   the missing local path disappears; the existing file remains and the remote
   URL is not probed or removed.
8. Select one entry in a temporary list and press **Ctrl+Delete**. Confirm only
   unselected entries disappear from the current view, the selected entry
   remains selected, and none of the underlying files are deleted. With no
   selected entry, confirm nothing is removed.
9. Press **Alt+Delete**. Cancel once and confirm the list is unchanged; confirm
   on a second attempt and verify the current listing clears, while files and
   saved album/playlist sources remain unchanged. Verify Delete shortcuts are
   inactive outside playlist selection mode and do not intercept text input.
10. In playlist context, verify **Ctrl+1/2** set ascending/descending direction
    and **Ctrl+4/5/6/7/8/9** choose Name/Extension/File size/Duration/Modified
    date/Random. Confirm the current item stays selected after deterministic
    sorts, random sorting disables the direction control, and the shortcuts
    do not act while a text field is focused or outside playlist context.
    Remap one sort shortcut in Keyboard Bindings and verify the remapped key
    works; Ctrl+3 title-metadata and Ctrl+0 folder sorting remain unavailable.

No apt runtime or build dependency was added.

## Manual verification — Playback

1. Open **Playback > Repeat Mode** and select Off, Repeat Playlist, then Repeat
   Current Item. Verify the current item repeats only in the last mode and the
   playlist wraps only in Repeat Playlist. With Off, confirm the existing
   playlist-end behavior remains unchanged.
2. Toggle **Playback > Shuffle Playback** and finish a playlist with at least
   four distinct items. Confirm each item is selected once before the shuffled
   cycle ends; enable Repeat Playlist and confirm another cycle starts without
   immediately repeating the item that just ended. The existing **Shuffle
   Playlist** action should still reorder playlist contents separately.
3. In **Playback Settings**, set Skip Intro to a small interval and open an
   item with no saved position; confirm it seeks past the intro. Reopen an item
   with a saved playback position and confirm the saved position takes
   precedence. Set Skip Outro and confirm playback advances at the configured
   threshold; set both skip values to 0 to disable them.
4. Enable **Hide mouse cursor during playback** and confirm the cursor hides
   only while media is playing, returning when paused. Disable it and confirm
   normal cursor behavior.
5. Use **Playback > Previous Chapter** and **Next Chapter** on media with
   embedded chapter metadata using mpv, GStreamer, and VLC. Confirm the current
   chapter changes and that media without chapters reports that navigation is
   unavailable.
6. Configure two non-overlapping custom skip intervals. Seek into each start
   and just before its end; verify forward seeks go to the exclusive end,
   positions in gaps are unchanged, and overlaps are rejected. Enable the
   backward-skip toggle on one interval and seek backward into it; verify the
   destination is 1 ms before its start. Confirm the other interval does not
   skip on a backward seek. Repeat on mpv, GStreamer, and VLC.
7. In Playback Settings, toggle remembered video/audio positions and verify
   video keeps the existing default while audio resume is opt-in. Toggle
   bookmark markers, seek thumbnails, tooltip, and mouse-drag pause; confirm
   click-to-seek remains unchanged. On mpv, enable matching external audio and
   open a local video with exactly one same-basename audio file.
8. In **Playback > Bookmarks**, toggle **Show bookmark list in this menu** off
   and on, reopen the submenu, and verify listed bookmark labels show timestamp
   and optional name; selecting one seeks to its timestamp. With enough
   bookmarks to exceed the window height, scroll the submenu to reach later
   entries. In Bookmark Editor,
   switch between current-file/current-playlist filters,
   grid/list view, batch shift selected timestamps, and reorder a pair. Add a
   bookmark with prompt enabled, jump to one with delete-after-jump enabled,
   then reopen and verify the saved order and contents. Import a PotPlayer
   UTF-16LE `.pbf` containing sub-second and duplicate-time bookmarks, then
   export a bookmark and confirm `[PlayRepeat]` and other PBF sections remain.
9. Select mpv and test pitch preservation, pitch shifting, Rubber Band, and
   FFmpeg `atempo` at 0.25x, 0.5x, 1.5x, and 2x. Confirm changing modes applies
   to current playback; unsupported filters must report an error. GStreamer
   and VLC retain native rate behavior.
10. Enable **Seamless playback** and test at least three compatible local
   playlist items on mpv, GStreamer, and VLC. Confirm playlist position
   advances across multiple transitions, including repeat/shuffle behavior;
   test resume seeks, manual next/stop, and end-of-playlist. Verify live or
   unsupported sources retain ordinary completion/open behavior. VLC's
   single-player queue may insert a decoder gap; no universal gapless output
   is claimed.
11. Repeat the repeat, skip, chapter, and cursor checks with each available
   backend. Backend availability and chapter metadata vary by host. Screen-
   saver inhibition is not implemented.

### Package validation

Build locally with `flutter build linux --release` and `./dist/build.sh deb`;
package installation automatically pulls in declared apt dependencies,
including `v4l-utils` and `dvb-tools` for V4L2 controls and DVB scanning, plus
`rclone` for S3-compatible and rclone-backed remote storage, and `udisks2`
for mounting ISO images through UDisks.
The Linux build host also needs the apt package `libmpv-dev` so CMake can find
the mpv headers and `mpv.pc`; the generated application continues to declare
the runtime package `libmpv2`, and `libmpv-dev` is not added to the `.deb`.
Existing apt dependencies include `curl`, `libsecret-tools`, `libdvdnav4`, and
`libbluray2`; apt installs the matching `libdvdread` and `libudfread` ABIs transitively. Flutter
packages `xml` and `path_provider` are resolved by `flutter pub get` and have
no separate apt packages.

## Manual verification — Video processing

1. Select the GStreamer playback backend and open a video. In **Video >
   Geometry and deinterlacing**, cycle through rotation/flip, aspect crop, and
   deinterlacing. Confirm the settings remain selected after restarting the
   app and reopening the file.
   In **Video > Geometry > Bottom margin**, try No margin, 5%, 10%, and 30%;
   verify the bottom edge is cropped by the selected share on mpv and GStreamer,
   then restore No margin. Also use `Ctrl+Alt+B` to cycle the setting and verify
   the displayed percentage; confirm the selected value persists after restart.
   On mpv, set 20% and enable **Subtitle only (no video crop)**. Confirm the
   video frame stays uncropped while embedded/external subtitles and live
   captions move upward. Disable the option and confirm the video crop behavior
   returns; verify this toggle is absent on GStreamer/VLC.
2. In **Video > Video Effects**, set gamma to `0.50`, `1.00`, then `2.00`.
   Confirm the middle value restores neutral output. Select blur and sharpen
   presets and confirm each visibly changes the image; use **Off** to restore
   the unfiltered picture. Before opening a GStreamer video, select **GLSL
   pixel shader > Grayscale** or **Invert colors** and verify its output; reset
   to **Off** before testing the default pipeline. This optional path requires
   a functioning OpenGL context.
3. Use a known side-by-side stereo sample, select **3D source to 2D view >
   Source layout > Side by side**, and switch between left/right eye. Repeat
   with a top-and-bottom sample. Confirm one eye fills the viewport, and
   **Disabled** restores the whole source image. This is 2D eye extraction,
   not stereoscopic display.
4. On mpv, test tagged SBS (`sbs2l`, `sbs2r`) and TAB (`ab2l`, `ab2r`) media.
   Use **Detect and select input layout (mpv)**, confirm the matching layout is
   selected, and verify right-first samples retain eye order. On mono and
   untagged media, confirm the detector reports unavailable metadata and does
   not change the layout. Then use **Source layout** manually and test **Stereo
   output** as 2D, full SBS, full TAB, red/cyan, green/magenta, and yellow/
   blue anaglyph variants, red/green gray, and row/column/checkerboard
   interleaving. Toggle **Swap left/right eyes** on left-first and right-first
   samples and verify the perceived depth/order reverses, then restore it.
   Confirm 2D shows the selected eye and each other mode preserves both views.
   Use glasses matching the chosen anaglyph colors;
   interleaving needs a compatible display. The menu does not enable
   shutter-glass synchronization or HDMI frame packing.
5. Create a thumbnail sheet and a consecutive capture sequence with a local
   seekable file. Set the sequence to 3 frames at 200 ms and confirm exactly
   three files with the selected format are produced; try PNG, JPEG, BMP, and
   WebP and open each result in an image viewer. Set a template such as
   `{media}-{date}-{index}` and confirm extensions and filename sanitation;
   verify a repeated template collision is reported instead of overwriting.
   On mpv, switch to frame intervals, pause or play a seekable clip, capture
   several frames at a short frame step, and confirm playback resumes if it
   began playing. Confirm the mode reports unsupported on GStreamer/VLC.
   Change thumbnail width, columns, margin, timestamp labels, media filename,
   label font size/boldness, and the optional Rein Player mark. Verify the
   title truncates cleanly and the layout remains intact, then restore PNG,
   5 frames at 700 ms, and the default 1472 px / 3-column / 8 px / timestamp-on
   layout with overlays off.
   Use **Tools > Copy Video Frame to Clipboard** and paste into an image
   editor; repeat on X11 and Wayland where available. Desktop screenshots
   remain distinct from video frame captures.
6. On mpv, open a known equirectangular 360° sample. Enable **360° Projection
   (mpv)**, confirm the flat view, choose another input projection only when
   the sample uses that layout, drag across the video to adjust yaw/pitch, and
   confirm the final view is retained after releasing the pointer. Disable it
   and confirm normal playback returns. Filter availability depends on the system
   libavfilter build; errors should be shown rather than silently ignored.
7. With **Auto-detect projection** enabled, open high-resolution equirectangular
   and 3×2 cubemap samples and confirm the selected projection; also test a
   normal panoramic video and verify the feature can be turned off when the
   aspect-ratio heuristic guesses incorrectly.
8. On mpv, open **Software effect stack (libavfilter)**. Enable several
   effects, reorder them, and confirm the image updates and the order persists
   after restart; clear the stack to restore the prior image. Try CAS and
   confirm it is labeled as an alternative, not WarpSharp. On constant-rate
   media at or below 60 fps, enable **Frame doubler** and check playback
   smoothness and CPU use; verify unsupported/missing FPS is reported and
   disables the stale effect chain. On known HDR media, compare **HDR to SDR
   tone mapping (CPU)** with it disabled. Then toggle **Auto-detect HDR and
   tone map (mpv, CPU)** and verify SDR media does not activate the filter when
   it reports ordinary transfer and peak metadata. Automatic detection is
   metadata-based; retain the manual option when metadata is missing.
9. Test regular stream recording on mpv, then on GStreamer and VLC with a
   regular local file. Confirm each MKV finalizes in the capture directory.
   On mpv, first leave codec at stream-copy and split off; confirm its default
   recorder is used. Then select H.264 or one-hour splitting and verify FFmpeg
   source recording starts and finalizes; check codec with `ffprobe`. FFmpeg
   source modes reopen the input from the current position and omit player
   filters, subtitles, and overlays. Do not seek/change streams during mpv
   recording. Then enable **Record audio only** and repeat on all
   three backends; confirm each `.mka` contains audio but no video using
   `ffprobe`, and that FFmpeg errors clearly when the source has no audio.
   Hourly split applies only to FFmpeg source recording. This mode reopens the
   source and never records rendered effects, subtitles, or overlays.
10. On mpv, GStreamer, and VLC, verify the resize condition defaults to
    **Do not resize**. Set a target such as 1280×720 and try smaller-than-
    target, larger-than-target, and always. Use landscape, portrait, and source
    dimensions on either side of the target; confirm the aspect ratio is
    preserved and the output fits the target box. On mpv, select each resize
    method and compare a high-detail frame; the method selector must remain
    mpv-only. On GStreamer, confirm changes apply during playback and do not
    break geometry, deinterlacing, subtitles, or texture output. On VLC, verify
    the UI explains that changes made during playback apply after opening the
    next media item. Restore **Do not resize**, confirm the original output
    returns, then restart and confirm target and condition persist. This is
    post-decode output scaling, not hardware decoder resizing. The GStreamer
    caps smoke test is not visual desktop validation.
11. On Debian/Ubuntu, keep **Flutter texture** selected first and verify
    playback, subtitles, controls, resizing, fullscreen, and frame capture.
    Stop playback, switch to **GStreamer OpenGL (glimagesink)**, then
    **GStreamer Vulkan (vulkansink)** and repeat on X11 and Wayland where
    available. Confirm failures for missing plugins, unsupported overlay
    embedding, or unavailable display handles are reported, and restore
    **Flutter texture** afterward. These checks are required before treating
    either direct sink as production-ready. On an mpv build with a
    user-installed, compatible VapourSynth runtime, load only a trusted `.vpy`
    script, verify the filter output, disable it, and test that a broken or
    unsupported script reports an error without silently falling back. The
    script runs with the user's permissions; no VapourSynth package is bundled
    by Rein Player.
12. On Linux with mpv selected and working GPU drivers, choose **Video >
    Hardware decoding (mpv; restart required) > Auto-safe**, restart the app,
    and play a local file with a codec supported by the GPU. Compare CPU/GPU
    usage and confirm playback remains correct. Test a codec or system without
    hardware support and verify mpv falls back to software. Choose **Off** and
    restart to confirm the previous software-only path; verify the menu is
    absent for GStreamer and VLC. Hardware capability and smooth 4K/8K output
    vary by system and are not guaranteed.
