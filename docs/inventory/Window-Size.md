# PotPlayer Window Size inventory

## Evidence and scope

Primary evidence is the four PNGs in [`PotPlayer/Window Size/`](../../PotPlayer/Window%20Size/), ordered by filename using `sort -V`. [`PotPlayer/Window Size.txt`](../../PotPlayer/Window%20Size.txt) has matching OCR markers `HALAMAN 001`–`004`. This count comes from the source image directory, not a PDF. Every percentage, checkbox, and key binding below describes the captured Windows dialog/menu, not a verified factory default.

## Page coverage

| Screenshot page(s) | Visible content |
|---|---|
| 1 | Player/menu context before opening Window Size. |
| 2–3 | **Window Size** menu and its close/transition state. |
| 4 | **Window Size Control** dialog. |

All four image pages and OCR markers are covered.

## Visible menu actions, values, and shortcuts

The menu offers **Minimize (to Taskbar/Tray)**, **Minimum size**, output-size choices **0.5x**, **1.0x**, **1.5x**, and **2.0x** (keys `1`–`4`); desktop-relative choices **30%**, **45%**, **60%**, and **75%** (`Alt+1`–`Alt+4`); **Maximum size** (`5`); **Fit to video aspect ratio** (`8`); **Custom size** (`9`); and **Set Custom Window Size...** (`0`).

**Maximize (to Desktop) / Restore** is `6`; **Maximize (to Screen) / Restore** is `7`. Fullscreen choices shown are **Keep AR** (`Alt+Enter`), **Stretch** (`Ctrl+Enter`), **Stretch by Keeping AR** (`Ctrl+Alt+Enter`), and **on Another Display** (`Ctrl+Shift+Enter`). **Increase Window Size** and **Decrease Window Size** show `Ctrl+Alt+Numpad +` and `Ctrl+Alt+Numpad -`; **Move Window** has a submenu. No shortcut is shown for **Window Size Control...**.

## Window Size Control dialog, captured state

The dialog defines four sizes relative to desktop size: `Alt+1` = `30%`, `Alt+2` = `45%`, `Alt+3` = `60%`, and `Alt+4` = `75%`. Each row has a **Default** button.

The **Window Size Limitation** note says it can adjust the window on playback start to avoid too-large or too-small windows. Two conditions appear: when 2x window width is smaller than `40%` of desktop width, and when it is larger than `90%` of desktop width. Both condition checkboxes appear unchecked in the screenshot. **Change to 2X Size** shows `90% (desktop size)`. These settings and thresholds are capture values, not endorsed defaults.

## Linux `.deb` status and safe adaptation

- **Current status:** The Linux app supports minimize, maximize/restore, and fullscreen through `window_manager`/`bitsdojo_window` in `lib/features/player_frame/controller/window_actions_controller.dart`. The main window is initially `420 × 350` (`lib/utils/constants/rp_sizes.dart`). The separate Navigator already has Automatic, `640×480`, `800×600`, `1024×768`, `1280×1024`, `1920×1080`, Fullscreen, and Custom presets in `lib/features/player_frame/views/navigator_settings_dialog.dart`; those set Navigator geometry, not the player window.
- **Safe plan:** If player-window presets are added, use desktop work-area bounds and the window manager's current size; offer a small finite set plus Custom and restore. Preserve the OS window manager's placement and minimum-size constraints, and treat Wayland compositor limitations as platform behavior rather than promising arbitrary placement. Keep video aspect-fit separate from window geometry. Any playback-start auto-adjustment should be opt-in, explain its threshold, and never resize unexpectedly on every file load.
- **Windows-only/inapplicable:** Taskbar/tray semantics and “another display” coordinates vary across Linux desktop environments; adapt to supported window-manager APIs rather than copying the Windows behavior literally.
- **Complexity / priority:** Low-to-medium complexity for presets; low-to-medium priority because maximize/fullscreen and Navigator sizing already exist.
- **Proposed apt dependencies:** None.
