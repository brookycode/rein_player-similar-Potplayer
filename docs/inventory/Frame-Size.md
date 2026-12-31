# PotPlayer frame-size inventory

## Evidence and scope

Primary evidence is the seven PNGs in [`PotPlayer/Frame Size/`](../../PotPlayer/Frame%20Size/), in natural filename order (`sort -V`). [`PotPlayer/Frame Size.txt`](../../PotPlayer/Frame%20Size.txt) has sequential OCR page markers `HALAMAN 001`–`007`, matching the seven screenshots. The image directory establishes the page count, not a PDF. Every selected preset, numeric field, and checked option below is only the state captured on screen, not a verified factory default.

## Page coverage

| Screenshot page(s) | Visible content |
|---|---|
| 1 | Player/menu context before opening the Frame Size controls. |
| 2–3 | **Frame Size** menu, preset submenu, and open **Add/Edit...** entry. |
| 4–5 | **Add/Edit Frame Size Preset** dialog: preset list and controls, then a selected custom preset with values. |
| 6 | Player/menu transition after the preset dialog. |
| 7 | **Screen Margin Settings** dialog. |

All seven images and OCR markers are covered.

## Menu items, options, captured state, and shortcuts

The **Presets** submenu includes **Add/Edit...**, **Cycle Frame Size Presets** (`Numpad 0`), and the selected **(Default)** preset, followed by **Zoom 1–3**, **Increasing width 1–3**, and **Increasing Height 1–3**. The neighboring controls show:

| Action | Shortcut shown |
|---|---|
| Actual/Last used size; Remember video size/position changes | No shortcut shown |
| Zoom In / Zoom Out | `Numpad 9` / `Numpad 1` |
| Stretch / Compress Horizontally | `Numpad 6` / `Numpad 4` |
| Stretch / Compress Vertically | `Numpad 8` / `Numpad 2` |
| Move Right / Left / Up / Down | `Ctrl+Numpad 6` / `Ctrl+Numpad 4` / `Ctrl+Numpad 8` / `Ctrl+Numpad 2` |
| Actual Position | `Ctrl+Numpad 5` |
| Increase/decrease top, left, bottom, or right margin | No shortcut shown |

The menu also shows **Operate margin changes only in fullscreen** and **Remember screen margin changes** both checked. These checks are captured state.

## Dialog details and captured values

- **Add/Edit Frame Size Preset** (pp. 4–5) has a preset list plus **Add**, **Delete**, **Up**, and **Down**; editable **Name**, **Position** (two fields), and **Size** (two fields); per-row **Default** buttons; and **OK**, **Cancel**, and **Apply**.
- On p. 4 the selected row is **(Default)** and the visible Position/Size fields display **Default**. On p. 5 **Increasing width 2** is selected; Position is `1, 1` and Size is `1.4, 1`. These are screenshot values, not application defaults or recommendations.
- **Screen Margin Settings** (p. 7) shows Top, Left, Right, and Bottom as `0`. **Operate only in fullscreen mode** and **Remember screen margin changes** are checked in that capture. The dialog offers OK and Cancel.

## Linux `.deb` status and safe adaptation

- **Implemented status:** The Linux `.deb` now has a root **Frame Size** menu with actual size/position resets, zoom and independent horizontal/vertical stretch/compress, movement, named presets, preset cycling, screen margins, fullscreen-only margins, and separate remember-size/position and remember-margin options. Defaults remain neutral, and both remember options start off so the existing viewport is unchanged.
- **Presentation semantics:** These controls transform the Flutter video presentation after decoding; they do not change source dimensions, decoded output dimensions, window geometry, or the existing Video > Resize and Pan & Scan settings. Presets include Default, Zoom 1–3, Increasing width 1–3, and Increasing height 1–3. The captured **Increasing width 2** size value is represented as 1.4×1, but its captured Position `1,1` is not copied: Linux offsets are centered at `0,0` and normalized to the output viewport, so PotPlayer's position coordinates are not claimed as equivalent. Other built-in zoom/step values are Linux implementation choices, not asserted PotPlayer factory defaults. Users can save up to 50 custom presets from the current transform, rename/update/delete/reorder them, and cycle through the list.
- **Margins and backend limits:** Four screen margins are percentages (0–30% each) applied as presentation padding, not the existing pixel crop. They can be limited to fullscreen and remembered independently. Flutter texture presentation supports scale/position on mpv, GStreamer texture, and VLC. An active external GStreamer video sink cannot be transformed by Flutter; scale/position changes are refused with an explanation, while the external sink continues to receive its normal output rectangle. No new apt dependency was added.
- **Shortcuts:** The screenshot's numpad controls are exposed through the existing remappable Linux keyboard bindings, initially matching the captured Numpad assignments. They are not hard-coded into the player; users can change them in Keyboard Bindings.
- **Code evidence:** [`frame_size_controller.dart`](../../lib/features/playback/controller/frame_size_controller.dart) owns the bounded presentation state and preset actions; [`frame_size_configuration.dart`](../../lib/features/settings/models/frame_size_configuration.dart) validates and serializes transforms/presets; [`video_screen.dart`](../../lib/features/playback/views/video_screen.dart) applies the texture presentation transform; [`menu_items.dart`](../../lib/features/settings/views/menu/menu_items.dart) exposes the Linux menu and remappable shortcut labels. [`window_actions_controller.dart`](../../lib/features/player_frame/controller/window_actions_controller.dart) remains responsible only for window geometry/fullscreen.
- **Complexity / priority:** Medium complexity; implemented for supported Linux presentation surfaces. A visual check on X11/Wayland, especially for external GStreamer sinks and fullscreen margins, remains necessary.
- **Proposed apt dependencies:** None.
- **Validation:** Flutter 3.50.4 / Dart 3.14.4; all 336 tests pass; Linux release and `.deb` 1.1.0 builds succeed. `flutter analyze` reports no errors or warnings; its non-zero result is from 108 informational diagnostics, predominantly Flutter material import deprecations. GUI/X11/Wayland validation is not available in the build environment.
- **Manual test steps:** On mpv, GStreamer Flutter texture, and VLC, try Zoom/Stretch, movement, actual size/position, presets, cycling, and a custom add/update/reorder/delete. Verify the default transform does not change the picture, and that toggling each Remember option controls restoration after restart. Set margins, confirm fullscreen-only behavior, and ensure the margins do not alter Video > Resize, Geometry pixel crop, Pan & Scan, or window size. Remap the numpad shortcuts in Keyboard Bindings and verify Ctrl+Numpad movement. With an active external GStreamer sink, confirm scale/position is refused with a warning and normal sink presentation continues.
