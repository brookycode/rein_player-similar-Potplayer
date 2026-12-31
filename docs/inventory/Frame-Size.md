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

- **Current status:** The Linux app supports window maximize/restore and fullscreen, but the inspected `WindowActionsController` does not expose video frame-size presets, directional frame scaling, or video margins. The main-window initial size (`RpSizes.initialAppWindowSize`) is `420 × 350`; that is window geometry, not decoded video-frame size.
- **Safe plan:** If this feature is added, make it presentation-only: preserve the decoded source and aspect ratio by default, apply explicit scale/crop/position transforms through the active playback backend, provide a reset, and bound custom values to the available output area. Keep video-frame transforms distinct from resizing the application window. Do not carry Windows numeric keypad assumptions over as hard-coded Linux shortcuts.
- **Code evidence:** `lib/features/player_frame/controller/window_actions_controller.dart` has window-level actions; no frame preset UI is present there. `lib/utils/constants/rp_sizes.dart` defines the app's initial window size, not PotPlayer's frame preset values.
- **Complexity / priority:** Medium complexity; medium priority after basic aspect-ratio correctness and window sizing.
- **Proposed apt dependencies:** None.
