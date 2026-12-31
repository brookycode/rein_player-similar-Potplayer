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

- **Implemented status:** A separate Linux **Aspect Ratio** menu and settings dialog now provide Keep Aspect Ratio (default), Stretch by Keeping Aspect Ratio, Stretch, and frame sizes 0.5×/1×/1.5×/2× of the output viewport. The override selector supports the current video viewport ratio (called **Default Display AR** in the UI), original source DAR, 4:3, 16:9, 16:10, 1.85:1, 2.35:1, square, and a user-defined integer ratio (1–10000 per dimension). **Ctrl+F5** cycles modes and **Ctrl+F6** cycles overrides; both use the existing remappable keyboard settings. Choices persist separately from source metadata. To preserve Rein Player's existing display behavior, the saved default override is **Default Original DAR**; the screenshot's selected **Default Display AR** is captured UI state, not assumed as the app's factory default. The current-viewport ratio is not physical-monitor calibration.
- **Backend scope:** Presentation modes and ratio overrides are applied through media_kit's mpv `Video.fit` and `Video.aspectRatio`. Existing fullscreen Keep AR/Stretch actions remain independent; fullscreen Stretch overrides the selected fit and output-scale mode, while an explicit ratio override can still affect mpv's video viewport. The menu remains visible on Linux with GStreamer/VLC selected but only gives a clear mpv-required notice; their native texture paths do not expose enough display-aspect controls for safe, consistent overrides. Windows TV-OUT and exact monitor calibration are not exposed. The existing Video > Geometry crop-aspect selector remains unchanged; it crops source pixels and is not the presentation override.
- **Omitted screenshot options:** Automatic mode switching based on a fullscreen margin threshold and subtitle-line/margin forcing are not duplicated here. Existing window fullscreen mode and Video > Geometry subtitle-only bottom-margin behavior remain separate. Windows output-device calibration cannot be inferred safely from the Linux compositor's logical viewport.
- **Code evidence:** [`aspect_ratio_configuration.dart`](../../lib/features/settings/models/aspect_ratio_configuration.dart) validates/persists mode, override, and custom ratio; [`aspect_ratio_controller.dart`](../../lib/features/playback/controller/aspect_ratio_controller.dart) applies Linux/mpv settings; [`video_screen.dart`](../../lib/features/playback/views/video_screen.dart) maps them to media_kit presentation fit/ratio; [`menu_items.dart`](../../lib/features/settings/views/menu/menu_items.dart) adds the root menu. Existing Video > Geometry continues to be managed by `VideoProcessingController`; [`window_actions_controller.dart`](../../lib/features/player_frame/controller/window_actions_controller.dart) owns the independent fullscreen mode.
- **Complexity / priority:** Medium complexity; implemented for mpv. Native GStreamer/VLC aspect-ratio presentation and automatic fullscreen-threshold switching remain gaps.
- **Proposed apt dependencies:** None.
- **Validation:** Flutter 3.50.4 / Dart 3.14.4; 343 full-suite tests pass, including configuration and shortcut tests. `flutter analyze --no-fatal-infos` passes; the default analyzer reports 109 info-level notices across the repository (including Flutter's `material.dart` deprecation), with no analyzer errors or warnings. Linux release and `.deb` builds pass. GUI aspect visual validation remains a manual step.
- **Manual test steps:** With mpv, try each mode on 4:3 and widescreen/anamorphic clips, rotate video, change the window size, and enter/exit fullscreen. Verify Default leaves the existing keep-aspect display unchanged; Cover and Stretch have visibly different expected results; each output-size option scales around the center; custom 21:9 and invalid dimensions behave as expected. Test Ctrl+F5/Ctrl+F6 and remap them. Compare Aspect Ratio > Override against Video > Geometry crop and Frame Size; confirm changing one does not change the others. Switch to GStreamer and VLC and confirm the explicit mpv-only notice, with existing fullscreen/geometry behavior still intact.
