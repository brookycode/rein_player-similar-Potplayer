# PotPlayer aspect-ratio inventory

## Evidence and scope

Primary evidence is the 13 PNGs in [`PotPlayer/Aspect Ratio/`](../../PotPlayer/Aspect%20Ratio/), numbered by filename order using `sort -V`. The corresponding [`PotPlayer/Aspect Ratio.txt`](../../PotPlayer/Aspect%20Ratio.txt) contains OCR markers `HALAMAN 001` through `013`, one per image. The screenshot folder, not a PDF, determines this page count. Menu selections, fields, and checks below describe only the captured state; they are not verified factory defaults.

The images show the Windows PotPlayer UI. Some labels are distorted in OCR; where that matters, the screenshot is the authority and uncertain values are called out rather than guessed.

## Page coverage

| Screenshot page(s) | Visible content |
|---|---|
| 1–2 | Player/menu context and the Aspect Ratio menu entry. |
| 3 | **Custom Aspect Ratio** dialog with Width, Height, OK, and Cancel. OCR does not reliably recover typed values; none are asserted. |
| 4–6 | Aspect Ratio menu and nested choices. See the menu/options list below; p. 5 opens the bottom-margin submenu and p. 6 returns to the main menu state. |
| 7–13 | **Aspect Ratio Settings** dialog and its open dropdowns: mode list, override-AR list, output-device list, custom-AR dialog, fullscreen condition, and subtitle-margin list. |

This accounts for all 13 sorted PNGs and all 13 sequential OCR markers; no page is omitted.

## Visible menu, options, captured state, and shortcuts

The menu's **Cycle Aspect Ratio Mode** action shows `Ctrl+F5`. Choices include **Keep Aspect Ratio (Recommended)**, **Stretch by Keeping Aspect Ratio**, **Stretch**, and **Keep Video Frame to 0.5x, 1.0x, 1.5x, or 2.0x Output Size**. The screenshot marks Keep Aspect Ratio as selected. The separate **Cycle Aspect Ratio** action shows `Ctrl+F6`; listed overrides are **Default Display AR (Recommended)**, **Default Original DAR**, `4:3`, `16:9`, `16:10`, `1.85:1`, `2.35:1`, and **Custom (4:3)**, with Default Display AR selected in the menu capture.

**Correct AR of Output Device** lists **Monitor**, **TV-OUT 4:3**, **TV-OUT 16:9**, and **Auto detect & correct**; Monitor is selected in the captured submenu. **Adjust AR to Window Size** and **Provide Bottom Margin for Subtitles** are also visible. The **As Bottom Margin** submenu lists **Reserve 1 line**, **Reserve 2 lines**, **Reserve 3 lines**, **Reserve available space**, and **Reserve available space even if no subtitles exist**; **Reserve 2 lines** is selected in the screenshot.

The enclosing player menu also shows **Fullscreen (Keep AR)** (`Enter`) and **Fullscreen (Stretch)** (`Ctrl+Enter`). These are surrounding player shortcuts, not extra Aspect Ratio Settings shortcuts.

## Dialog details and screenshot state

| Page(s) | Controls and values visible |
|---|---|
| 7–8 | **Aspect Ratio Settings** exposes AR Mode, Override AR, Output Device, **Adjust AR to Window Size**, fullscreen-only mode switching based on a margin threshold, subtitle bottom-margin controls, and OK/Cancel. The visible mode is **Keep Aspect Ratio (Recommended)**. The fullscreen-condition checkbox and subtitle margin checkboxes appear unchecked in these captures. |
| 8–10 | The open AR Mode list repeats the four fit/frame-size options above. The open Override AR list shows the standard ratios and **Custom (4:3)**. The output-device list shows Monitor and TV-OUT options. Do not treat a highlighted list item as a persisted application preference. |
| 11 | **Custom Aspect Ratio** subdialog offers Width and Height fields. The OCR rendering is ambiguous about the field contents, so no numeric custom ratio is recorded. |
| 12–13 | The fullscreen condition shows a threshold of `5%` and **Stretch by Keeping Aspect Ratio** as the associated mode; the condition is not checked in the captured state. Subtitle-margin actions include forcing subtitle output into the bottom margin, resizing the image to create that margin, and limiting it to fullscreen; the boxes appear unchecked. The margin selector shows **Reserve 2 lines**; p. 13 displays its alternatives. |

All shown values, checked/unchecked states, and selected rows are captured state only, not confirmed defaults.

## Linux `.deb` status and safe adaptation

- **Current status:** **Partial.** Video > Geometry already has an opt-in crop-aspect selector (`original`, `4:3`, `16:9`, `21:9`, `16:10`, `1.85:1`, `2.35:1`, and square) for mpv/GStreamer. That crops the video image; it is not the same as all four PotPlayer AR modes, user override AR, monitor/TV-OUT correction, or the fullscreen threshold rule. The window-actions controller implements window minimize/maximize/fullscreen, not video AR overrides.
- **Safe plan:** Keep the existing crop selector intact. Only add a distinct presentation fit/stretch mode if the backend supports it and its semantics are clear; do not duplicate crop ratios or silently stretch. Keep display-output calibration and Windows TV-OUT controls out of the Linux UI. Persist any user override separately from source metadata, and test anamorphic/DAR metadata, rotated video, window resizing, and fullscreen transitions on each supported backend.
- **Code evidence:** `lib/features/settings/views/menu/menu_items.dart` and the video-processing controller already define the crop-aspect feature; `lib/features/player_frame/controller/window_actions_controller.dart` handles window actions only. Do not replace existing Video Geometry behavior to add a separate presentation mode.
- **Complexity / priority:** Medium complexity; high visual-correctness priority, with the basic preserve/fit modes before custom ratios or output-device calibration.
- **Proposed apt dependencies:** None.
