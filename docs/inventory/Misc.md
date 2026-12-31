# PotPlayer Misc inventory

## Evidence and scope

Primary evidence is the 28 PNGs in [`PotPlayer/Misc/`](../../PotPlayer/Misc/), sorted naturally by filename with `sort -V`. [`PotPlayer/Misc.txt`](../../PotPlayer/Misc.txt) has matching consecutive OCR markers `HALAMAN 001`–`028`. The page count is from the image directory, not a PDF. These are Windows PotPlayer screens; checked boxes, current preset, selected entries, and displayed values describe captures only, not factory defaults.

Some OCR is fragmentary on pp. 15–19. Those pages are recorded as transition/player states without guessing at illegible controls.

## Page coverage

| Screenshot page(s) | Visible content |
|---|---|
| 1–2 | **Misc** submenu with **Default preset** selected and **Manage Presets...**. |
| 3–13 | **Configuration Management** dialog, its preset actions and Auto-Preset condition controls, and successive expanded menus/values. |
| 14 | Misc submenu showing **Default preset** and **Option 1**. |
| 15–19 | Sparse player/menu transition captures; OCR does not reliably identify additional labels or settings. No additional feature is inferred from them. |
| 20 | **Misc > Other > Format** submenu; **Hour:Minute:Second** is visible. |
| 21 | **Misc > Player > General Settings** entry. |
| 22–28 | **General Settings** dialog and expanded choices for language, stay-on-top, file-open behavior, taskbar/tray, and remaining general toggles. |

Together these ranges cover every PNG and every OCR marker without a gap.

## Menus, settings, and captured state

**Manage Presets** exposes **Add**, **Duplicate**, **Activate**, **Up**, **Down**, **Rename**, and **Delete**. The Configuration Management dialog also shows:

- **Reopen current item when preset is manually activated** (unchecked in the capture).
- **Copy preset values into default preset when preset is manually activated** (unchecked).
- **Return to previous preset at playback end when preset is auto activated** (unchecked).
- **Activate default preset at program start** (unchecked).
- Auto-Preset conditions for **File name**, **Album name**, **Power source state**, **File duration (sec)**, **Video size**, **Video FourCC**, **Video FPS**, and **Video aspect ratio**.

The displayed controls include threshold/range fields and condition-specific dropdowns, but their values are partly clipped or OCR-corrupted. No numeric condition value is transcribed. The current preset is **Default preset** in pp. 1–3; p. 14 also lists **Option 1**. These menu captures do not establish which options are defaults.

The **Other > Format** path shows **Hour:Minute:Second** selected. The **General Settings** views show an **Interface language** choice with **Auto select (recommended)** and a large language list; a **Stay on top** selector with **Never**, **When files opened**, **Always**, **While playing**, and fullscreen-related choices; **When files opened** playlist behavior; and taskbar/tray icon choices. The capture shows **Never** for Stay on top and **Add together similar files to playlist** for the file-open behavior. The OCR around the icon choice and the remaining multi-instance/update/window-position options is imperfect; those controls are visible, but their complete selected state is not asserted. The language list includes many Windows-localized names and cannot be treated as an exhaustive or Linux-ready locale list.

The surrounding player menu (visible across the captured group) includes **Preferences...** (`F5`), **Playlist...** (`F6`), **Control Panel...** (`F7`), **Playback/System Info...** (`Ctrl+F1`), **About...** (`F1`), and **Exit** (`Alt+F4`). These are not shortcuts specific to the Misc settings. No reliable keyboard shortcut is shown for preset management or General Settings.

## Linux `.deb` status and safe adaptation

- **Implemented subset:** Linux **Misc > Stay on top** persists **Never**, **When media is open**, **Always**, and **While playing**. The default is **Never**, preserving the prior default behavior. The policy follows the player media/playing state; the existing manual pin still works, and fullscreen retains its existing always-on-top behavior. Linux **Configuration Management** supports adding a snapshot of current settings, duplicating, activating, moving, renaming, deleting, updating from current settings, and importing/exporting an individual preset as versioned JSON. Presets store a validated subset of app settings, excluding local paths, audio devices, capture coordinates/output directories, recent media, and other machine-specific values; excluded values remain unchanged when a preset is activated or imported. Automatic conditions include case-insensitive file-name and album-name text, local media duration/dimensions/FPS/aspect ratio, exact video FourCC, and AC/battery state when Linux exposes it in `/sys/class/power_supply`. Conditions within one rule are ANDed; the first matching preset in the displayed order is activated before media setup. Album/FourCC/video metadata is read from local files with `ffprobe`; network/live sources can use filename and available power-state conditions only. Import appends one preset, validates its JSON/settings/rule fields, assigns a fresh ID, and rejects duplicate names rather than replacing existing presets. Activation saves settings without reopening the current item; because some controllers cache settings, the UI warns that a restart may be needed. The file-open playlist policy and language selection already exist elsewhere, so they are not duplicated in Misc.
- **Remaining gaps:** Import/export of the entire preset collection; returning to a previous preset at end of playback; time-format selection beyond the visible captured **Hour:Minute:Second** state; and general multi-instance/update/window-position options are not implemented. Album/FourCC metadata conditions cannot match remote sources; power conditions do not match where sysfs power status is unavailable. The screenshot's unchecked startup/default/reopen behavior is not inferred or enabled.
- **Safe boundary:** Preset files are limited to 1 MiB, use a versioned JSON format, and never execute imported content. Presets do not import `.dsf`/XML or replay registry state, shell commands, or codec/renderer IDs. Settings are applied by overlaying a validated preset onto current settings, preserving excluded local configuration and avoiding automatic media reopening. Metadata is read from local media with the existing Debian package's `ffmpeg`/`ffprobe`; failures are logged and surfaced while normal playback continues.
- **Windows-only/inapplicable:** Windows taskbar/tray integration and registry-based configuration have no direct Linux equivalent. The Windows power-source condition is adapted to AC/battery detection through Linux sysfs; it cannot match when the system exposes no readable power supply. Translate the language list to the app's supported locale set rather than copying Windows names verbatim.
- **Manual verification:** On Linux, open **Misc > Stay on top** and test each mode. Verify **When media is open** applies while paused and clears when playback is closed, **While playing** applies during playback and clears when paused/stopped, **Always** persists across restart, and **Never** leaves manual pin and fullscreen behavior unchanged. In **Misc > Configuration Management**, add a preset, change a preference, activate it, and verify that settings return without changing local paths/devices; test duplicate/rename/update/delete and move order. Add rules for album tags, FourCC, video dimensions/duration, and AC/battery state; verify conditions combine with AND and list order resolves competing matches. Export a preset, import it into a second profile, confirm local paths/devices are preserved, and check duplicate-name/invalid-version/oversize imports are rejected without overwriting existing presets. Test a remote source where metadata is unavailable, confirm playback continues if `ffprobe` cannot read a file, and restart to verify cached controller values.
- **Complexity / priority:** Stay-on-top and named configuration presets are implemented for Linux. Automatic metadata matching is partial; remaining screenshot controls remain scoped as gaps.
- **Dependencies:** No new apt dependency. `ffmpeg` (including `ffprobe`) is already a runtime dependency of the `.deb`.
