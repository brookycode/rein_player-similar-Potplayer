# PotPlayer Skins inventory

## Evidence and scope

Primary evidence is the 42 PNGs in [`PotPlayer/Skins/`](../../PotPlayer/Skins/), ordered by filename using `sort -V`. [`PotPlayer/Skins.txt`](../../PotPlayer/Skins.txt) has the matching sequential OCR markers `HALAMAN 001`–`042`. The image directory sets the count; it is not inferred from a PDF. The check marks, selected skin/theme, percentages, and menu style below are captured state, not verified factory defaults.

The screenshots show Windows PotPlayer menus, Windows file-manager folders, and Windows skin formats. OCR is noisy for some labels; the visible menus/settings dialogs were used to resolve options.

## Page coverage

| Screenshot page(s) | Visible content |
|---|---|
| 1–3 | **Skins** menu, current skin, and logo submenus. |
| 4–10 | **Logo Settings**, open position choices, logo-file list, and repeated state for playback-off/starting-playback logo controls. |
| 11–18 | Color-theme submenu and **Custom Color Theme** dialog, including HSB/RGB controls and theme menu states. |
| 19–27 | **Skin Advanced**: on-screen-control method, opacity, per-window zoom menus, and color-theme options. |
| 28 | **Touch Feature** submenu. |
| 29–30 | **Context Menu Design** and **Context Menu Style** submenus. |
| 31–38 | **Skin Settings** dialog and opened dropdowns for installed skins, touch behavior, menu design/style, transparency, and menu size. |
| 39–40 | Windows folders showing installed skin files and a menu XML file. |
| 41–42 | **Context Menu Items & CmdIDs** tree and its visible commands/shortcut column. |

All 42 images and their OCR markers are covered.

## Visible options, values, checks, and shortcuts

The Skins menu shows **Default Skin** selected (`Default.dsf`) and a **Window Frame Skin** (`WindowFrame.dsf`). **Logo (while playback is off)** and **Logo (while starting playback)** can use **[Skin defined]**, **<Default logo>**, or `PotPlayer.png`; the starting logo shows **Same as 1st logo**. **Logo Settings** shows position **Center** and an unchecked **Change logo randomly on each loading** option. The open position list contains **Center**, **Tile**, **Stretch**, and **Fit**. A Windows Logos folder capture shows `PotPlayer.png`.

The color-theme captures include HSB and RGB theme choices and a **Custom Color Theme** dialog with HSB **Sat** and **Hue** plus RGB component fields. In the shown dialog the values read **Default**; the OCR does not reliably recover the numeric components. A later Skin Advanced capture shows **Custom Color Theme**, **HSB color theme** checked, and **RGB color theme** unchecked. These are captured states, not defaults.

**Skin Advanced** contains:

- **On Screen Control** method, **Disable auto hide of OSC while mouse cursor is over it**, and **Opacity (70%)**. In the main captured state the method is **Disable** and the auto-hide-disabling box is checked.
- **Zoom Skinned Windows** controls for Main, Playlist, Control Panel, Capture, Broadcast, and Chat/Browser. The open percentage menus show **Do nothing**, **100% (Recommended)**, `125%`, `150%`, `175%`, and `200%`; the shown recommendation is 100%.
- **Color theme** choices including **Do not use (Recommended)** and **Custom Color Theme**.

The **Touch Feature** submenu lists **Do not use**, **Use when a Touch Input device is available (Recommended)**, and **Always use**; the middle option is selected in the menu capture. **Context Menu Design** lists **Skin defined/Default (Recommended)**, **Default**, and **Simple popup menu** (`SimpleMenu.xml`); the first is checked. **Context Menu Style** has **Auto select (Recommended)** checked, with **System default**, **Style #1 (defined in skin)**, **Style #2 (defined in skin)**, and **Use system dark menu mode** visible.

The **Skin Settings** dialog shows **Default Skin - Default.dsf**, touch behavior **Use when a Touch Input device...**, skin-defined/default menu design, **Auto select (Recommended)** menu style, system dark menu mode unchecked, context-menu transparency `100%`, and menu size **Large (in touch skin mode only)** with `125%` in the adjacent size selector. Among its visible toggles, **Enable window animations** is checked; auto-hide main window, auto-resize on fullscreen pop-ups, use video skin at program start, disable switching, remember per-mode size/position, keep window size while switching, reverse elapsed/remaining times, and correct playback times according to speed are unchecked in that captured dialog. Pp. 32–38 open the related list controls; list highlights are not confirmed settings.

Pp. 39–40 show Windows Program Files folders containing `Default` and `WindowFrame` PotPlayer skin files and `SimpleMenu.xml`. Pp. 41–42 expose a tree of context-menu sections (including Open, Tools, Playback, Video, Skins, Misc, Frame Size, Aspect Ratio, and Window Size) and commands such as fullscreen, Preferences, Playlist, Control Panel, Playback/System Info, About, and Exit. Visible enclosing-menu shortcuts include `Enter`, `Ctrl+Enter`, `F5`, `F6`, `F7`, `Ctrl+F1`, `F1`, and `Alt+F4`; no per-skin setting shortcut is shown. These Windows skin resources and identifiers are not portable Flutter skin APIs.

## Linux `.deb` status and safe adaptation

- **Implemented subset:** The Linux root menu now has a **Skins** group. It allows a user-selected PNG, JPEG, or WebP logo for the no-media/idle screen, with **Center**, **Tile**, **Stretch**, and **Fit** positioning. The path and position persist in app settings. The default remains the existing ReinPlayer placeholder with no custom image; the position defaults to **Center**. The picker rejects empty files and files larger than 16 MiB, and a missing/invalid saved image shows an explicit placeholder error. This is a Flutter-native idle-logo adaptation, not a PotPlayer skin loader.
- **Remaining gaps:** No logo is shown while playback is starting, logos are not randomized on load, and the HSB/RGB palettes, skin bundles, window zoom, touch mode, OSC modes, and context-menu design/style controls are not implemented. ThemeMode remains the existing Flutter dark theme.
- **Safe boundary:** Keep the player UI native to Flutter. Never parse or execute `.dsf`/XML skin bundles as code. Do not emulate Direct3D, registry, or Win32 menu behavior on Linux.
- **Windows-only/inapplicable:** `.dsf` skins, Windows Program Files folders, Direct3D9/11/OpenGL OSC mode switches, and Windows dark context-menu integration are not evidence of Linux capabilities.
- **Manual verification:** With no media loaded, open **Skins > Set Idle Logo** and select a supported image; verify Center, Tile, Stretch, and Fit, then restart and confirm the selection persists. Clear the logo and confirm the original ReinPlayer placeholder returns. Move or remove the selected image and confirm the load error is visible. Start playback and confirm the logo is only used on the no-media screen.
- **Complexity / priority:** The implemented idle-logo subset is low-to-medium complexity; full skin parity remains high complexity and low priority.
- **Dependencies:** No new Dart or apt dependency. The existing `file_picker` package is reused.
