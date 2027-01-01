# PotPlayer Control Panel inventory

## Evidence

Primary evidence comes from `PotPlayer/Main.pdf` pages 15–18 and 25–48.
The screenshots show four tabs and PotPlayer equalizer/preset controls.
They are captures, not proof of Linux defaults or exact Windows behavior.

| Page(s) | Visible content | Linux implementation |
|---|---|---|
| 15–18 | Audio, Video, Subtitle, Playback tabs | Implemented as `ControlPanelModal` with direct tab entry and F7 |
| 25–44 | Audio equalizer and ten-band presets | 10-band presets, custom gains, enable/disable, per-backend apply |
| 45 | Video adjustment tab | Brightness, contrast, saturation, hue, reset |
| 46 | Subtitle position and sync | Track selection, enable/disable, sync earlier/later/reset, Up/Down/Left/Right positioning and subtitle font settings |
| 47 | Subtitle Font dialog | Existing Subtitle Settings Font tab, font family/size/bold/color/outline controls |
| 48 | Playback seek, speed, and A-B fields | Seek, slower/faster/default speed, add A-B segment |

## Linux `.deb` status

- Audio: application/system volume, audio output, track selection, equalizer,
  mpv-only channel/sync/balance/layout/sample-rate/pitch/voice controls.
- Video: brightness, contrast, saturation, hue and reset.
- Subtitle: track selection, enable/disable, sync, position arrows, and the
  existing font/position/advanced/loading settings dialog.
- Playback: backward/forward seek, playback speed, reset to 1x, and A-B segment
  editor.

Windows DirectSound/WASAPI/DMO/MFT, exact speaker/HRTF modes, and
second-output pass-through controls are excluded.

## Validation

- 357 Flutter tests pass serially, including equalizer/native output checks.
- Static analysis has no warnings or errors; informational Flutter API
  deprecation notices remain in existing UI code.
- Linux release build and `.deb` package build pass under Flutter 3.50.4.

Manual checks: X11/Wayland subtitle position arrows, 1x playback reset,
audio/video/backend controls, font settings, and F7 remapping.
