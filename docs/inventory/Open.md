# PotPlayer `Open.pdf` inventory

## Source and scope

The source is [`PotPlayer/Open.pdf`](../../PotPlayer/Open.pdf), an 84-page
screenshot PDF without a searchable text layer. This inventory records visible
Open actions, controls, shortcuts, and screenshot states. A selected item or
checked box is only the state shown in that screenshot, not proof of a
factory-wide default.

## Open menu

The Open submenu is visible on p. 1 and repeated in later screenshots. `>`
indicates a submenu.

The surrounding PotPlayer menu shown in the screenshots also includes
Navigate (F3), Tools, Album/Favorites, Close Playback (F4), Playback,
Subtitles, Video, Audio, Filters, Skins, Misc, Frame Size, Aspect Ratio,
Window Size, Fullscreen (Keep AR; Enter), Fullscreen (Stretch; Ctrl+Enter),
Preferences (F5), Playlist (F6), Control Panel (F7), Playback/System Info
(Ctrl+F1), About (F1), and Exit (Alt+F4). These are context; this inventory
tracks the Open submenu and its related dialogs.

| Menu item | Shortcut shown | Linux `.deb` implementation |
|---|---:|---|
| Open File(s)... | Ctrl+O | Opens multiple audio/video and M3U/M3U8/PLS files. Filter submenu provides All supported, Video, Audio, Playlist, and All files. |
| Open URL... | Ctrl+U | Opens a validated URL; recent and file-URL lists, delete-selected/clear-all history, open-file-location, optional clipboard prefill, exclusion of URL favorites from history, and processing a remote subtitle URL are implemented. Remote subtitle loading supports HTTP(S) SRT/VTT/ASS/SSA URLs with mpv. |
| Open Folder... | F2 | Opens a selected local folder and its first media item; a follow-up option includes subfolders (checked by default). |
| Open FTP/WebDAV/HTTP... | Alt+F12 | Implemented as Linux remote storage: FTP/FTPS, WebDAV, HTTP(S), S3-compatible buckets, or configured rclone remotes. FTP/WebDAV and S3 credentials use the Linux keyring. The explicit Connect flow validates root-directory listing before persisting a new remote; supplied credentials stay in memory during this preflight and are stored in the keyring only after success. |
| Open File/URL(s) from Clipboard | Ctrl+V | Opens the first valid clipboard path/URL and queues further valid lines. |
| Default Open Action > | F12 | Selectable Files, Open URL, Open Folder, and Open File Navigator actions are persisted and invoked by F12. The screenshot shows Open File Navigator selected; the app's factory default is Files. |
| Navigate > | — | Uses the existing Navigator dialog; see [`Navigate.md`](Navigate.md). |
| Open Screen Capture | Ctrl+S | Linux screen capture is implemented; also remains available under Tools. |
| Open Webcam/Other Device | Ctrl+J | Enumerates `/dev/video*`, displays the bound Linux driver, and opens V4L2 through mpv, VLC, or GStreamer's `v4l2src` URI handler. Device Settings can optionally pair it with a selected GStreamer audio capture source. |
| Open Analog TV | Ctrl+W | Uses a detected V4L2 tuner; Device Settings exposes supported numeric controls and manual tuner frequency through `v4l2-ctl`. |
| Open Digital TV (DVB) | Ctrl+K | Lists DVB adapter/frontends, scans with a selected `dvbv5-scan` frequency table, and opens a discovered service through the selected playback backend. DVB EIT events feed an in-app program guide and an HLS rolling timeshift buffer. |
| Device Settings... | Alt+D | The remappable Alt+D binding opens the Linux V4L2 device/settings dialog, which shows the detected driver and adjusts writable integer/boolean/menu controls with `v4l2-ctl`; kernel modules are not changed by the app. |
| DVD/Blu-ray Settings... | — | Sets preferred audio language codes for disc playback with mpv (comma-separated codes; blank by default), a disc-subtitles toggle, resume automatically/prompt/start-from-beginning, minimum Blu-ray playlist duration (0–3600 seconds; 0 preserves existing selection, 180 matches the screenshot), an opt-in direct main-title selection (mpv only; off by default), and an opt-in per-disc playlist chooser (mpv only; off by default). Direct selection prefers the main-title index reported by libbluray and falls back to the longest relevant playlist; it may bypass menus but does not guarantee logo skipping or main-feature identification. The chooser displays playlist ID, duration, chapter/clip counts, and libbluray's main-title marker; cancel leaves playback unchanged. These policies apply only to automatic mpv Blu-ray selection; an explicitly selected MPLS is played directly. Existing settings migrate the subtitle toggle from the global subtitle preference; new settings default enabled. The existing subtitle-language preference is reused. Open > Disc Navigation exposes mpv's menu/title-menu/popup, directional, select, and previous commands only while an optical disc is playing with mpv. GStreamer Blu-ray source/navigation, COM/CLSID, exact DVD logo policy, and Blu-ray seamless/normal method remain unavailable or inapplicable. |
| Open DVD | Ctrl+D | The menu opens a selected optical drive with mpv or VLC; GStreamer also uses its DVD source when the installed plugin supports it. Rein Player does not assign Ctrl+D to DVD because that chord already toggles the developer log. |
| Open DVD files (*.IFO)... | — | Selects an IFO file, finds its `VIDEO_TS` root, and opens the structure through the chosen backend. |
| Open Blu-ray | Ctrl+Alt+D | Opens a selected optical drive with mpv or VLC when their Blu-ray support is available. GStreamer Blu-ray input is not supported. |
| Open Blu-ray files (*.MPLS)... | — | Selects an MPLS file and locates its containing `BDMV` root. mpv opens the selected numeric playlist ID directly using `bd://mpls/<ID>`; VLC retains its disc-level title behavior and cannot guarantee the exact playlist. |
| Load Subtitle... | Alt+O | Loads SRT/VTT/ASS/SSA subtitles with the mpv backend. |
| Add Subtitle... | — | Existing subtitle-load action is available in the Subtitles menu. |
| Combine Subtitle... | — | Combines multiple SRT, WebVTT, ASS, or SSA files into one time-sorted SRT track with mpv. ASS/SSA dialogue is converted to plain text; inline override styling is not preserved. |
| Reload Subtitle | Ctrl+Alt+Y | Reloads the last subtitle file loaded in the current app session (mpv backend). |
| Reopen Current/Last Item | Ctrl+Y | Reopens the active media item, the most recently successfully loaded item from the current session, or the last successfully loaded absolute local path after an app restart. URL and other scheme-based sources are not persisted. |
| Load External Audio... | — | Existing action; available with the mpv backend. |
| Open Drive -D: | — | Windows drive-letter action; not applicable to Linux. |

The PotPlayer screenshot menu does **not** show Open IPTV, direct ISO actions,
or a generic DVD/Blu-ray folder action. These are Linux-specific Rein Player
additions, not entries inventoried from this PDF.

## Dialogs and visible values

| PDF page(s) | Screen and visible controls | Default/state shown |
|---|---|---|
| 1–2, 4, 7, 9, 13–17, 19, 21, 23, 25–26, 33, 35, 37, 39, 67, 69, 71, 74, 76, 78–82, 84 | Open submenu and highlighted Open/Navigate actions | Shortcuts are displayed beside menu actions. Page 13 is a neutral player view. |
| 3 | File picker with locations and file-type filter: All supported files, Video files, Audio files, Playlist files, All files | All five filter choices are available from the Open submenu; All supported files is the initial filter. |
| 5–6 | Open URL: URL entry, Store only entered URLs (prevents storing playlist-played URLs), Auto paste URL from clipboard, Process subtitles; File URL List and Recent URL List tabs; Open file location; Clear all/Delete selected; OK/Cancel | All three checkboxes appear unchecked; File URL List is visible on p. 5, Recent URL List on p. 6. The screenshots do not establish factory defaults. Rein Player supports deleting a selected history entry, clearing all history, optionally excluding saved URL favorites from history, and loading an entered subtitle URL in the current mpv session. |
| 8 | Folder picker with Include subfolders, Select Folder, and Cancel | Include subfolders is checked in the screenshot and defaults to true in the app. |
| 10–12 | FTP/WebDAV/HTTP dialog: title and saved-connection selector/Delete; connection type; Host/Root path; username/password; port; SSL, UTF-8, Passive, Save; FTP access mode; Path; file/name/size/date list; Show panes side by side; Connect/Open/Add to Playlist/Delete/Close | Screenshot shows FTP, port 21, Auto access, UTF-8 on, Passive off, Save on, panes side-by-side on. Type options: FTP, WebDAV, HTTP. FTP access: Auto, WinInet API, FFmpeg API. |
| 15–16 | Default Open Action submenu: Files, Open URL, Open Folder, Open File Navigator | The screenshot's selected radio item is Open File Navigator. The app's factory default is Files. |
| 17, 19, 21, 23, 25–26 | Navigate submenu: Files (F12), Subtitles, Albums, URLs, FTP/WebDAV/HTTP Servers, Bookmarks, Menus (Ctrl+F12), Current File, Navigation Settings | Menus (Ctrl+F12) opens Menu Navigator directly in Rein Player. FTP/WebDAV/HTTP Servers, Bookmarks, and Current File appear disabled in the screenshot. |
| 18, 20, 22, 24 | File, Subtitle, Album, and URL Navigator windows | Sidebar shows last-played folder, common locations, and navigator sections. On Linux, File Navigator also offers mounted local/network paths from `/proc/self/mountinfo` in place of drive letters. Album view contains Default/This PC; URL view shows saved Radio.asx, TV.asx, and a YouTube entry. The shown content panes say “File not found.” |
| 27–28 | Navigation settings: color/view, opacity, navigation-pane width/type, preview/search, content-pane type, rollover behavior, home folder, font, size, line spacing, thumbnails, add-to-playlist actions, categories, and system locations | Screenshot values include opacity 100%, pane width 22%, preview/search/rollover/video thumbnails on, font Segoe UI 18, Custom window size 80%, line spacing 6. Add-to-playlist toggles and most listed navigator categories/locations are checked. Rein Player persists a custom home folder, pane width (120–440 px), opacity (10–100%), text scale (75–150%), visibility for Desktop/Downloads/Videos/Music/Pictures/Documents quick locations (visible by default when present), mounted/network location visibility (enabled by default), file-search visibility (enabled by default), List/Tiles/Details/Thumbnails file layouts (List default; Details shows file type, size, and modified time; Thumbnails displays local image previews and on-demand local-video thumbnails), window presets, a custom base background color (default `#1D1D1D`), a separate sidebar color (same as the base color by default), primary text color (white by default), secondary text color (default `#B0B0B0`), and an optional system font family. Hover preview is off by default: local BMP/GIF/JPEG/PNG/WebP images and local videos show their previews; album, URL, remote, bookmark, current-file, subtitle, and chapter entries show metadata without fetching remote media. URI user-info, query, and fragment are redacted in hover metadata. Subtitle, Remote Servers, Bookmarks, Current File, and Chapters are independently hideable sections. Subtitle Navigator also opens in a separate dialog and has remappable Ctrl+Shift+S shortcut. Chapter list displays mpv metadata; optional auto-skip is disabled by default, mpv-only, and skips matching case-insensitive configured title keywords to the next chapter. Screenshot values are not assumed app defaults. |
| 29–32 | Color picker; opacity list; Normal/List/Tile view selectors; window-size selector | Opacity choices are 10–100%; window choices include 640×480, 800×600, 1024×768, 1280×1024, 1920×1080, Fullscreen, and Custom. Rein Player supports these sizes plus Automatic (default) and Custom 40–100% (default 80%); fixed presets are constrained to the available display. Screenshot values are not assumed to be app defaults. |
| 34, 36, 38, 40 | Screen-capture loading view and missing-device errors for webcam, analog TV, and BDA digital TV | Error screenshots report no video device/audio capture filter or no BDA device; they show no configurable default. |
| 41–44 | Device Settings tabs and screen-capture method | Tabs: Screen Capture, Webcam, Analog TV, Digital TV, DVD/Blu-ray. Capture shows Fixed Area via DXGI 1.2 selected; methods also include Specific Window, Fixed Area via DirectDraw, and Game Capture (D3D8–12, DirectDraw, OpenGL, Vulkan). These Windows capture modes have no direct implementation in Rein Player's Linux screenshot path. |
| 45–51 | Screen-capture frame-rate and capture-settings dialogs | Screenshot capture resolution is 1280×720 at 30 FPS (recommended); list includes 1, 5, 10, 15, 20, 24, 25, 29, 30, 35, 40, 45, 50, 55, 60 FPS. Capture options include mouse cursor, split/broadcast frames, keep each capture window on top, translucent windows, hardware mode, and smooth-filter choices (off, Windows basic, Daum low/basic/medium/high). PIP is off; primary area is Capture 1 and size/H/V are each 50%. Linux Live Screen Capture separately offers the same discrete FPS choices (default 30) and optional GStreamer Gaussian smoothing. These options do not affect still screenshots or reproduce the Windows/Daum filters. |
| 52–53 | Webcam and Analog TV device settings | Device/type/format/audio selectors, audio-capture device/input, Rescan Devices, Preview audio, and Enable timeshift. Analog TV additionally shows tuner input and channel 2. Device lists are empty in the screenshots; Preview audio is checked and timeshift is off. Linux exposes V4L2 devices and driver-supported controls instead. Device Settings displays writable numeric, boolean, and menu controls, plus only discrete pixel-format/size/frame-rate modes reported by `v4l2-ctl`; no mode is applied by default, and the user must select and apply one. Optional Preview audio defaults off and is available with the GStreamer backend; it enumerates Audio/Source devices supplied by PipeWire, PulseAudio, or ALSA, with an explicit dropdown selection. On enabling preview, the first enumerated source is initially selected. The new opt-in timeshift records H.264/AAC (AAC optional) into a rolling local HLS playlist and plays it through the selected mpv, VLC, or GStreamer backend. The recorder retains about 60 minutes at four-second segments (900 playlist entries); actual duration depends on segment length and no byte-size limit is promised. Timeshift defaults off, as in the screenshot. Physical V4L2 and optional audio hardware are required for runtime validation. |
| 54–56 | Digital TV (BDA/HDTV) device settings | Device; Device Type Auto/ATSC/DVB-C/DVB-S/DVB-T; demuxer; CLSID; Microsoft tuning method; new connection; timeshift (1 minute); background EPG parser. Screenshot selects Auto device type, Custom demuxer, new connection on, and leaves tuning-method/timeshift/EPG options off. Demuxer choices include Microsoft MPEG2 (recommended), CyberLink, Built-in, ArcSoft, and Custom. Linux DVB scanning and service playback use adapter/front-end and frequency tables. `dvbv5-zap --record --all-pids` supplies the transport stream; the app parses EIT short-event and extended-event data plus content and parental-rating descriptors, displays event schedule and these fields in the selected service's program guide, and writes a rolling HLS buffer capped at 2 GiB or 60 minutes, whichever comes first. The currently selected mpv, VLC, or GStreamer backend plays the loopback HLS URL. IPTV XMLTV remains a separate source. BDA demuxer/CLSID and Microsoft tuning options are not applicable; other descriptors, character tables, and complete DVB schedule semantics remain limited. |
| 57–65 | DVD/Blu-ray settings and dropdowns | DVD location Default (recommended) or Custom; navigator; CLSID; menu/audio/subtitle language (Default language); Display DVD Subtitles on; Auto Resume Prompt before playback resumes; Auto Skip Normal Playback. Resume choices are start beginning/prompt/resume last scene; skip choices are normal/play menu (skip logo)/play movie (skip logo and menu). Blu-ray Playback method is Seamless Playback (recommended) or Normal Playback; minimum chapter processing is 180 seconds. The language lists include Indonesian, which is highlighted in the captured state. Rein Player's Linux DVD/Blu-ray Settings persists preferred audio language codes, a disc-subtitles visibility toggle, a resume choice, minimum Blu-ray playlist duration, an opt-in main-title selection, and an opt-in per-disc playlist chooser. Automatic mpv selection prefers `bd_get_main_title` from libbluray and falls back to the longest relevant playlist; manual selection displays IDs, duration, chapter/clip counts, and the reported main-title marker. Open > Disc Navigation also exposes mpv's `discnav` menu/title-menu/popup, direction, select, and previous commands for an active optical-disc URI. The native mpv menu command is not a reliable skip-logo or main-feature detector. This dialog does not add GStreamer or VLC navigation. The chooser is mpv-only and cancel leaves playback unchanged. A selected MPLS file is always played directly. For existing settings without the subtitle toggle, its value follows the existing global subtitle-enabled preference; new settings default enabled. mpv enforces hidden subtitles with `sub-visibility` and restores the previous mpv value after leaving the disc; other backends use the existing subtitle-track disable API. Automatic resume is the app default to preserve its previous behavior; the prompt option is opt-in. mpv's `bd://mpls/<ID>` path supports exact MPLS playback from the file picker. GStreamer Blu-ray disc source/navigation, Windows COM/CLSID, exact DVD logo/menu policy, and Blu-ray seamless/normal method remain unsupported or inapplicable. `libbluray2` is already a `.deb` runtime dependency and brings `libudfread0` transitively. Native build uses apt package `libbluray-dev`, which pulls `libudfread-dev`; no new runtime dependency is added. |
| 66–68 | DVD playback failure and Open DVD menu state | Error says the DVD cannot be found; the screenshot does not establish a Linux behavior/default. |
| 69–70 | Open DVD files (*.IFO) and file picker | IFO file (*.ifo) and All files filters; IFO is selected. |
| 71–73 | Open Blu-ray / Open Blu-ray files (*.MPLS) and file picker | MPLS files (*.mpls;*.mpl) and All files filters; MPLS is selected. |
| 74–75 | Load Subtitle... and subtitle picker | Subtitle files and All files filters; Subtitle files is selected. |
| 76–77 | Add Subtitle... and subtitle picker | Same visible subtitle-file filter choices as p. 75. |
| 78–79 | Combine Subtitle... and Reload Subtitle menu rows | No dialog or option values are shown. Reload Subtitle shows Ctrl+Alt+Y. |
| 80 | Reopen Current/Last Item menu row | Shows Ctrl+Y. Rein Player reopens the active item, the most recently successfully loaded item in the current session, or the last successfully loaded absolute local path after an app restart. URL and other scheme-based sources are not persisted. |
| 81–83 | Load External Audio... and audio picker | Audio files and All files filters; Audio files is selected. |
| 84 | Open Drive -D: menu row | Windows drive-letter action; no Linux equivalent. |

The settings screenshots show the values selected in those captures; they are
not sufficient to infer universal PotPlayer factory defaults. The Linux
app's persisted defaults are recorded separately where verified from code.
In the current app code, URL history saving defaults on, clipboard prefill
defaults off, the file filter defaults to All supported files, and F12 defaults
to Files. Process subtitles is a per-dialog action, unchecked initially; it
loads the entered remote subtitle into the current media rather than playing
the URL as media.

## Linux implementation notes

- The file picker accepts multiple known audio/video files and M3U/M3U8/PLS
  playlists. All five PDF filter categories are selectable.
- Navigator Settings can customize the sidebar background independently; it
  defaults to the base Navigator background color.
- Navigator Settings can customize primary and secondary text colors
  independently. The primary color applies to labels and content names; the
  secondary color applies to muted labels and icons.
- Removable and network mount shortcuts can be hidden from the Navigator;
  they remain visible by default.
- Album, URL, Menu, Subtitle, Remote Servers, Bookmarks, Current File, and
  Chapters Navigator sections have persisted visibility toggles; the File
  section remains available.
- Optional hover previews display local BMP, GIF, JPEG, PNG, and WebP images
  and extract local video thumbnails on demand using the existing `.deb`
  `ffmpeg` dependency. Album/URL/remote/bookmark/current-file/subtitle/chapter
  entries show hover metadata only (no remote fetch); URI credentials, query,
  and fragment are redacted. This does not implement every PotPlayer
  rollover/source behavior.
- Subtitle Navigator remains available as a Navigator section and can also
  open as a separate dialog; Ctrl+Shift+S opens it and is remappable.
- Optional chapter-title auto-skip is mpv-only and off by default. Configure
  comma-, semicolon-, or newline-separated case-insensitive keywords in
  Navigator Settings; a match seeks to the start of the next chapter.
- File view can be switched among List (default), Tiles, Details, and
  Thumbnails. Thumbnails displays local image previews and loads local-video
  thumbnails for visible grid items; selecting it does not change hover-preview
  preferences.
- Opening an MPLS file selects its exact numeric playlist ID with mpv's
  `bd://mpls/<ID>` URI. This is an mpv-specific feature; VLC retains its
  disc-level title selection, and GStreamer Blu-ray disc source/navigation is
  unsupported.
- Ubuntu 24.04 VLC 3.0.20 reports both libbluray access and demux modules in
  `vlc --list`; the app's VLC `bluray:///...` URI mapping test passes. The host
  validation installed apt packages `vlc-bin` and `vlc-plugin-base`, which are
  not new Rein Player dependencies. No physical Blu-ray disc was available, so
  end-to-end disc playback remains unverified.
- For automatic mpv Blu-ray opening, the configurable minimum playlist
  duration uses libbluray's title-list filter and falls back to all titles if
  none qualify. Direct main-title selection is optional and off by default; it
  prefers `bd_get_main_title` and falls back to the longest relevant playlist.
  An optional per-disc chooser shows libbluray playlist metadata and lets the
  user select a playlist before opening; cancel leaves playback unchanged.
  Both paths may bypass a menu but cannot guarantee logo skipping or film
  identification.
- Linux quick-location paths use `$XDG_CONFIG_HOME/user-dirs.dirs` or
  `~/.config/user-dirs.dirs` when available, expanding `$HOME` and accepting
  absolute paths. Desktop, Downloads, Videos, Music, Pictures, and Documents
  are supported. Unrecognized or invalid entries fall back to standard user
  folders; missing directories are hidden from the Navigator.
- Remote Open creates a persistent remote navigator entry. FTP/FTPS,
  WebDAV, and HTTP(S) use `curl`; passwords are managed through the Linux
  keyring. S3-compatible buckets can be configured directly with an access
  key, secret key, region, and optional endpoint; the secret stays in the
  keyring, while `rclone` performs authenticated listing/download operations.
  Existing `rclone` remotes can also be browsed by configured remote name. The
  explicit Connect flow validates the root listing before saving the connection;
  its supplied password is passed in memory and stored in the keyring only
  after a successful listing.
- Local integration tests exercise HTTP auto-index listing and download plus
  WebDAV `PROPFIND` listing, including media filtering, same-origin links,
  folders with trailing slashes, and URL-encoded folder names. Local FTP tests
  cover passive and active listings; authenticated HTTP root preflight is also
  covered. Xtream channel/category requests and HTTP XMLTV retrieval are tested
  against loopback servers. XMLTV dates with invalid calendar values, times,
  offsets, or trailing data are ignored; valid numeric UTC offsets are
  normalized. FTPS/TLS, actual S3 providers, configured `rclone` remotes, and
  real IPTV provider stream playback still require user-approved service-level
  validation; do not use production credentials. No apt dependency was added.
- IPTV supports M3U/M3U8 files and HTTP(S) playlist URLs, Xtream Codes live
  channels, grouping, and optional XMLTV current/next program information.
  Xtream credentials and stream URLs are kept out of URL history and the
  persisted media location; stream playback requires a compatible selected
  backend. Provider-specific catch-up, VOD, and Xtream EPG APIs are not
  included.
- URL history is stored in app settings only when enabled; an individual
  selected entry can be deleted or the whole history cleared. URLs containing
  user-info credentials or common query/fragment credential parameters are not
  saved.
  URLs opened directly from clipboard are not added to history. Automatic
  clipboard prefill is optional. A configurable Default Open Action is
  persisted and bound to F12. The optional **Store only URLs entered here**
  setting excludes saved URL favorites from history; its default is off to
  preserve the app's previous behavior. Direct URL submissions remain
  eligible for history.
- **Process subtitles** downloads HTTP(S) SRT/VTT/ASS/SSA URLs up to 16 MiB and
  applies the contents to the current mpv playback without saving them to
  history or disk. Other playback backends report that external subtitle
  loading requires mpv. Reload Subtitle re-fetches the last remote subtitle
  URL; changing media clears that remote reload target. No apt package was
  added (`http` is already an application dependency).
- Subtitle combination accepts SRT, WebVTT, ASS, and SSA, and is limited to the
  mpv backend. ASS/SSA dialogue and timestamps are converted to SRT; inline
  override styling and non-dialogue event effects are not preserved.
- DVB opens the selected service without changing the user's persisted playback
  backend. `dvbv5-zap --record --all-pids` feeds both the EIT parser and FFmpeg;
  FFmpeg stream-copies the selected program into four-second MPEG-TS segments.
  A loopback-only HTTP server exposes a rolling HLS playlist to the selected
  backend. Complete segments are pruned to a maximum of 2 GiB or 60 minutes,
  whichever comes first. EPG events come from DVB EIT short-event descriptors;
  tuner/hardware behavior and backend HLS decoding need manual validation.
- The Linux DVD/Blu-ray Settings dialog has a Preferred audio languages text
  field with Save/Cancel; enter comma-separated language codes (such as
  `eng,ind`), blank by default. It applies mpv's `alang` only to optical-disc
  playback. The previous mpv audio-language preference is restored before
  ordinary media playback. The existing Subtitle > preferred languages setting
  supplies mpv's `slang`; no new apt package is added.
- V4L2 cameras use mpv, VLC, or GStreamer. Linux chooses the kernel driver;
  the app only reports it and adjusts writable numeric, boolean, and menu
  controls exposed by the device through `v4l2-ctl`. Device Settings also
  displays and applies device-reported discrete V4L2 pixel-format, size, and
  frame-rate modes; no mode is selected or changed until the user explicitly
  applies it. Continuous size/rate ranges are not expanded into invented
  choices. Analog frequency support depends on tuner/driver capability.
- Optional V4L2 audio preview is off by default and requires GStreamer.
  Device Settings enumerates installed GStreamer `Audio/Source` devices and
  lets the user choose one; enabling preview initially selects the first
  detected source. Video and audio are opened in one pipeline with a shared
  GStreamer clock; audio is sent to the system default output. Seeking and
  speed changes are disabled for this live input. The `.deb` includes
  `gstreamer1.0-pipewire`, `gstreamer1.0-pulseaudio`, and
  `gstreamer1.0-alsa` so the corresponding GStreamer source plugins are
  available. Physical A/V synchronization and device behavior need manual
  validation; no sync-accuracy claim is made.
- V4L2 timeshift is an independent GStreamer HLS recorder, opt-in and off by
  default. It records the selected V4L2 device to a rolling local playlist and
  opens that playlist with the user's selected playback backend, so the recorder
  continues while playback is paused or seeks. Optional selected audio is
  encoded into the same HLS output. The rolling playlist keeps up to 900
  segments with a four-second target (about 60 minutes, depending on actual
  segment duration); it does not enforce a byte cap. `x264enc`/`hlssink2` and,
  for audio, `avenc_aac` are supplied by dependencies already declared for the
  `.deb`; there are no new apt packages. Hardware validation is still required.
- The PDF assigns **Alt+D** to Device Settings. Rein Player now binds this as a
  remappable Linux-only shortcut; the existing Ctrl+D developer-log shortcut
  and Ctrl+Alt+D Blu-ray shortcut remain unchanged. Alt+D uses a distinct
  modifier mask and does not collide with either binding.
- Open Screen Capture still saves a desktop screenshot (through the Wayland
  Screenshot portal or the X11 GDK root window). A separate Open > Live Screen
  Capture action now requests a ScreenCast portal stream and displays its
  PipeWire video through the GStreamer Flutter-texture pipeline. It requires a
  ScreenCast-capable portal provider; provider behavior on Wayland/X11 needs
  runtime validation. This does not implement PotPlayer's DXGI/DirectDraw/
  game-capture sources or branded Windows smooth filters. Live Screen Capture
  has a separate configurable 1–60 FPS cap and optional GStreamer Gaussian
  smoothing; these are Linux-native alternatives, not PotPlayer filter parity.
  `videorate` comes from the already-declared `gstreamer1.0-plugins-base`
  package and `gaussianblur` from `gstreamer1.0-plugins-bad`; no apt package is
  added for these controls.
- DVB scanning uses `dvbv5-scan` with a selected installed or user-provided
  frequency table. `dvbv5-zap --record --all-pids` supplies the selected
  transport stream to the app, which parses EIT short-event and
  extended-event descriptors, including item details and numbered text
  fragments, and shows a program guide. Text supports UTF-8, UTF-16BE,
  ISO-8859-1/15, and ISO-6937 combining accents; other selected DVB character
  tables remain unsupported. FFmpeg stream-copies the selected service into
  four-second MPEG-TS files and a loopback HLS playlist; retention is capped
  at 2 GiB or 60 minutes, whichever comes first. The current playback backend
  is retained. Supported standards and available services depend on tuner,
  table, region, permissions, and backend. The existing IPTV XMLTV guide is
  separate. EIT event descriptions support short-event data and numbered
  extended-event text/item descriptors; other EIT descriptor types, DVB
  encodings outside the listed subset, and complete schedule semantics remain
  limited.
  BDA-specific demuxer/CLSID and Microsoft tuning are not applicable.
- DVD input can use mpv, VLC, or GStreamer when its DVD source plugin exists.
  Blu-ray uses mpv or VLC. This app has no GStreamer Blu-ray disc source or
  navigation pipeline; GStreamer HDMV stream handling alone is not full disc
  navigation, menu, playlist, or BD-J integration.
  Selecting an MPLS file locates the BDMV root, but exact playlist selection
  depends on the backend and is not guaranteed.
- The Linux DVD/Blu-ray Settings action stores preferred audio-language codes
  and applies them to mpv optical-disc playback via `alang`. Empty is the
  default. The existing Subtitle settings preferred-language list uses mpv's
  `slang`. These settings do not claim to control VLC or GStreamer. Resume
  prompt remains opt-in. The optional direct-playlist setting can bypass
  interactive Blu-ray menus on mpv but is not an exact DVD logo/menu policy.
  CLSID is a Windows COM/DirectShow concept and is not applicable on Linux.
  Open > Disc Navigation now exposes mpv's `discnav` commands for menu/title
  menu, Blu-ray popup, directional movement, select, and previous/back while
  an optical-disc URI is playing with mpv. BD-J availability depends on the
  installed mpv/libbluray build and the disc. VLC and GStreamer are not wired
  to this dialog; GStreamer still has no Blu-ray source/navigation pipeline.
  This menu control is not a reliable skip-logo or main-feature detector.
  Blu-ray seamless/normal method remains backend-specific and is not exposed
  as an app setting. Ctrl+D remains assigned to the developer log.
- VLC receives DVD/Blu-ray ISO images directly using its `dvd://` or
  `bluray://` source URI; it does not mount them first. Other supported
  backends mount the image read-only through `udisksctl` (from the `udisks2`
  apt package), validate `VIDEO_TS` or `BDMV`, and remove the loop-device
  mapping on Stop, source change, or shutdown. UDisks/polkit authorization and
  the selected backend must permit access; Blu-ray remains unsupported with
  the GStreamer backend.
- Manual ISO check: with VLC selected, open DVD and Blu-ray `.iso` files and
  verify direct playback without a new loop mount. With mpv or GStreamer,
  verify read-only mounting and that Stop releases the loop device. These ISO
  images should contain `VIDEO_TS` or `BDMV` respectively. Polkit may request
  permission to attach/mount a loop device for the latter backends.
- Screen capture reuses the Linux-native capture implementation. No additional
  dependency is introduced for this Open group.
- The `.deb` depends on `libdvdnav4` (DVD navigation; it pulls the
  distribution's matching `libdvdread` ABI), `libbluray2` (Blu-ray support),
  `v4l-utils` (`v4l2-ctl` for V4L2 controls), `dvb-tools` (`dvbv5-scan`
  and DVB frequency tables), `rclone` (S3-compatible and configured
  rclone remote listing/downloads), and `udisks2` (`udisksctl` for ISO loop
  setup and mounting). These are apt packages. The Flutter
  `path_provider` package stores DVB scan results in the application support
  directory; it is resolved by `flutter pub get` and has no separate apt
  package.
- Linux device nodes still require suitable user permissions (commonly the
  `video` group). Disc playback availability depends on the drive, selected
  backend build, and system library support; Windows BDA and drive-letter
  actions have no Linux equivalents.
- Webcam/Analog TV manual test: with a real V4L2 device, open Device Settings,
  compare the choices with `v4l2-ctl --device /dev/videoN --list-formats-ext`,
  apply a supported mode, and confirm the device reports/streams with it.
  Confirm a device exposing only continuous ranges does not show a fabricated
  discrete mode. For audio preview, select GStreamer, reopen Device Settings,
  enable Preview audio, choose a detected source, close the settings, and open
  the device. Confirm audio and video are both audible/visible, volume changes
  affect the audio, and live seeking/speed changes are not applied. Turn
  Preview audio off and reopen to verify the existing video-only path is
  unchanged. Repeat with available PipeWire, PulseAudio, or ALSA sources;
  physical A/V synchronization remains unverified. For timeshift, open Device
  Settings, enable timeshift, optionally select an audio source, and open the
  device. Wait for the first segment, then seek backward and forward while
  confirming capture continues; pause playback and verify that the buffer keeps
  growing. Switch media or stop playback and confirm the recorder and temporary
  playlist are removed. Check recorder errors are reported and that the
  timeshift toggle remains off by default.
- DVB manual test: scan a supported terrestrial/cable frequency table, open a
  service, and verify playback uses the selected backend without changing its
  saved preference. Open Digital TV again and select Program Guide; wait for
  EIT events, then verify timeshift seeking within the retained playlist.
  Leave playback running beyond the selected 60-minute limit or use a high
  bitrate stream to check that old complete segments are pruned. This requires
  a DVB tuner and broadcast containing EIT; neither is available in the
  validation environment.
- Disc-language manual test: choose Open > DVD/Blu-ray Settings, enter a
  preferred audio code (for example `eng,ind`), save, then open a disc with
  mpv and verify its selected audio track. Clear the field and verify mpv's
  default selection; reopen an ordinary file to confirm the disc-only
  preference does not alter it. VLC and GStreamer intentionally ignore this
  mpv-specific setting.
- Disc-navigation manual test: play an optical disc with mpv, open Open >
  Disc Navigation, and verify menu, title-menu, popup, directional, select,
  and previous commands. Repeat with ordinary media and with VLC/GStreamer;
  the dialog must not send commands for those cases. A physical disc is
  required to validate menu behavior; none was available in this environment.

## Related player note (not shown in `Open.pdf`)

The app and playback backend do not impose a fixed 720p, 1080p, 2K, 4K, or 8K
resolution ceiling. Actual playback depends on the file's codec/profile, the
selected backend, decoder support, available memory, and CPU/GPU performance.
On Linux, **Video > Hardware decoding (mpv; restart required)** can opt in to
mpv's `auto-safe` hardware mode; it is off by default and requires compatible
system GPU drivers. The player retains software decoding as the default/fallback.
4K/8K playback is not guaranteed to be smooth, and no 8K hardware validation
has been performed.
