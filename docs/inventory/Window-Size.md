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

## Linux `.deb` implementation and remaining gaps

- **Implemented:** The Linux Window Size menu retains minimize, maximize/restore, and fullscreen, and adds minimum/maximum size, 0.5×/1×/1.5×/2× video-output sizing, four configurable desktop-work-area width presets (defaults 30%, 45%, 60%, 75%), video-aspect fitting, validated custom dimensions (420–8192 logical pixels), 10% size increase/decrease, and work-area placement/movement (center, corners, directional nudges). Sizes are centered on the display containing the current window; desktop presets preserve the existing whole-window aspect and are bounded by the visible work area. Custom and video-size actions respect the existing 420×350 minimum. The video-fit action requires known decoded dimensions and estimates non-video controls from the existing 16:9 windowed layout.
- **Shortcuts:** Alt+1–4 apply the configurable desktop presets. Ctrl+Alt+Numpad +/- resize by 10%; Ctrl+Alt+Numpad 2/4/6/8 nudge the window; Ctrl+Alt+Numpad 5/7/9/1/3 place it at the center/corners. All are remappable through the existing keyboard settings.
- **Window Size Control:** The dialog edits and resets the four desktop percentages, and values persist in Settings. Screenshot-captured automatic playback-start size limitation is not implemented: its threshold/“2X Size” behavior is ambiguous, and the captured checkboxes are off. It will not resize windows unexpectedly.
- **Platform limits:** The visible work area comes from `screen_retriever` (already present transitively through `window_manager`, now declared as a direct Dart dependency); when a desktop does not report a work area, the controller falls back to its full display bounds. Desktop/compositor policy may ignore requested position or size, particularly under Wayland; a successful method call does not guarantee compositor compliance. Minimize uses the normal desktop minimize action, not a taskbar/tray promise. Placement is limited to the display containing the window; arbitrary “another display” selection is not implemented.
- **Unimplemented screenshot actions:** The separate 6/7 maximize modes, single-key 1–9/0 actions, auto-adjust threshold conditions, and fullscreen-on-another-display are not duplicated. Existing maximize/restore and fullscreen controls remain. Navigator sizing controls its own window only.
- **Dependencies:** No new apt package. No new package resolution was needed; `screen_retriever` 0.2.0 was already locked transitively.
- **Validation:** Flutter 3.50.4 / Dart 3.14.4; focused Window Size/shortcut tests and full suite, static analysis, Linux release build, and `.deb` packaging pass. Interactive X11/Wayland placement, hardware/video visual checks, and custom desktop-specific work-area behavior still require manual validation.
- **Manual test steps:** On Linux with a windowed player, apply each desktop percentage and confirm it remains within the current display work area; change percentages in Window Size Control and restart to verify persistence. Try 0.5×–2× with known-dimension video, missing video metadata, custom minimum/maximum dimensions and invalid values, minimum/maximum, fit-to-video with different aspect ratios, increase/decrease, corner/center placement and directional nudges. Exercise Alt+1–4 and Ctrl+Alt+Numpad shortcuts after remapping; verify shortcuts do not fire in text fields. Repeat on X11 and Wayland and note when the compositor limits or ignores geometry requests.
