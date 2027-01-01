# PotPlayer System Info inventory

## Evidence and scope

Primary evidence is the 55 PNGs in [`PotPlayer/System Info/`](../../PotPlayer/System%20Info/), naturally ordered by filename with `sort -V`. [`PotPlayer/System Info.txt`](../../PotPlayer/System%20Info.txt) has sequential OCR markers `HALAMAN 001`–`055`, matching the image count. Page count is taken from the screenshot folder rather than a PDF. The media title, stream values, hardware fields, selected tabs, and listed processes are the state of this Windows capture and sample media; they are not defaults or generic system requirements.

OCR quality drops on dense metadata, Direct3D tables, and shortcut grids. The page groups below preserve the visible section/topic without asserting illegible values.

## Page coverage

| Screenshot page(s) | Visible content |
|---|---|
| 1 | Main player menu with **Playback/System Info...** (`Ctrl+F1`). |
| 2–3 | **Playback/System Information** view and media/playback information. |
| 4 | File-related list including font/mime-type entries. |
| 5–17 | File/stream metadata: general file properties, video stream, audio stream, and multiple text/subtitle streams. |
| 18–24 | CPU and Direct3D/device capability information, including adapter/feature data. |
| 25 | Memory information. |
| 26–29 | Windows process list and additional rows/scroll states. |
| 30–32 | Program Info, copyright, and version-history views. |
| 33–35 | Command Line reference/help. |
| 36–55 | Keyboard Shortcut reference tables across player, playback, subtitles, video/audio, tools, window, and miscellaneous actions. |

The ranges cover pages 1–55 without gaps. OCR on the shortcut pages is imperfect; where a chord or label is not clear in the image it is not expanded into a guessed command.

## Visible data and shortcuts

The opening menu shows **Playback/System Info...** with `Ctrl+F1`. The dialog's visible sections include **Playback Info**, **File Info**, **System Info**, **Video Info**, and **Decoder** (the tab text is partly distorted by OCR). Pages 2–17 show the currently loaded Matroska sample's playback/file/codec data, embedded font entries, one video stream, an audio stream, and many subtitle/text streams. One legible example is a reported frame rate of `24000/1001 FPS`; other metadata values vary with the sample and should not be carried into app defaults. The repeated subtitle pages show per-stream IDs, format/codec, language, default/forced flags, and stream size where legible.

Pages 18–24 show CPU identification and Direct3D capability tables, including Windows display/adapter data. Page 25 shows memory totals/availability; pp. 26–29 list Windows processes. These are host diagnostics, not portable player capabilities. Pages 30–32 show program version/build, copyright, and version-history text; pp. 33–35 show command-line switches and descriptions. Pp. 36–55 display a long categorized shortcut reference; visible examples include the enclosing `Ctrl+F1` entry, fullscreen/window chords (`Ctrl+Enter` and `Ctrl+Shift+Enter` appear in the reference), and numerous category-specific actions. OCR recognition of individual rows is not sufficiently reliable to reproduce the entire keymap here; use the screenshots for exact chords.

## Linux `.deb` status and safe adaptation

- **Current status:** The app already implements a compact **Playback / System Information** dialog in `lib/features/settings/views/playback_system_info_dialog.dart`. It reports the selected playback backend (mpv, GStreamer, or VLC), playback status, media location, position/duration, operating system/version, app version/build, and Dart version. It is not a Windows hardware/process monitor or full codec inspector.
- **Expanded Linux status:** The dialog now probes local media with `ffprobe`,
  lists container, duration, bitrate, stream type/codec/profile, resolution,
  audio sample rate/channel layout/language/title, and reports Linux
  `/proc` processor/memory totals when available. It refreshes and copies a
  selectable diagnostic summary. Remote/live/non-file sources are labeled
  unavailable rather than guessed. No ffprobe apt package is added: it uses
  the existing `ffmpeg` `.deb` dependency.
- **Safe plan:** Retain the current backend-aware dialog as the Linux baseline. Add media metadata only from the active playback/probe path and label it as media-derived; keep sensitive paths selectable/copyable only by deliberate user action. For host diagnostics, use documented Linux APIs and show unavailable fields honestly. Do not attempt to enumerate Windows processes, query Direct3D caps, or map those values to Linux GPU capability claims. Keep the existing `Ctrl+F1` behavior where supported, and make any new system shortcut configurable rather than replacing the shortcut framework.
- **Windows-only/inapplicable:** Direct3D/DXGI tables, Windows process names, Windows memory categories, registry/copyright details, and Windows command-line switches do not translate directly to Linux. Treat the captured codec/sample data as an example, not a tested guarantee for every backend.
- **Complexity / priority:** Medium for media-file metadata and basic Linux OS/app details (the latter already exists); high for full cross-backend host diagnostics. Low-to-medium priority beyond the current dialog.
- **Proposed apt dependencies:** None.
