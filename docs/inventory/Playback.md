# Playback.pdf inventory

This inventory covers all 73 screenshot pages in `PotPlayer/Playback.pdf`.
The screenshots show Windows UI. Windows-specific shell, registry, driver,
priority, and Recycle Bin behavior is not a Linux `.deb` requirement. A
checkbox or selected value below records the screenshot state only; it is not
assumed to be Rein Player's default.

## Pages 1–6: Playback menu and bookmarks

### Playback menu (p. 1)

| Item | Screenshot detail | Shortcut / state shown |
|---|---|---|
| Play/Pause Playback | Toggle playback | `Space` |
| Play Previous/Next Item | Playlist navigation | `PgUp` / `PgDn` |
| Chapter/Bookmark | Bookmark submenu | `H` |
| Jump (to) | Seek, frame, keyframe, subtitle, and scene navigation submenu | See p. 7 |
| Speed | Playback-rate and audio time-stretch submenu | See p. 10 |
| Skip | Skip controls and setup submenu | `Shift+\`` shown on p. 12 |
| Playlist | Playlist actions | No shortcut shown |
| A-B Repeat | Set/operate repeat segment | `B` |
| Repeat Playback | Disable, repeat playlist, or repeat current item | No shortcut shown |
| Seamless Playback | Multi-file preload/combine options | No shortcut shown |
| Use shuffle playback mode | Toggle-style menu item | Screenshot unchecked |
| Remember playback positions | Toggle-style menu item | Screenshot unchecked |
| Hide mouse cursor during playback | Toggle-style menu item | Screenshot checked |
| Prevent screen saver during playback | Toggle-style menu item | Screenshot checked |
| Close playback when playlist ends | Toggle-style menu item | Screenshot unchecked |
| Send played and related files to Recycle Bin | Windows shell integration | Screenshot unchecked; no exact Linux equivalent |
| Show time info on tooltip when seeking | Navigation-bar tooltip option | Screenshot unchecked |
| Show thumbnail previews on navigation bar | Thumbnail option | Screenshot unchecked |
| Show markers of bookmark/chapter on nav bar | Navigation-bar marker option | Screenshot checked |
| Playback Settings... | Opens Playback Settings | No shortcut shown |

The enclosing PotPlayer menu also shows window sizing/fullscreen actions,
Preferences (`F5`), Playlist (`F6`), Control Panel (`F7`), Playback/System Info
(`Ctrl+F1`), About (`F1`), and Exit (`Alt+F4`). Those are not all Playback
features and are inventoried in their respective feature groups.

### Chapter/Bookmark submenu and editor (pp. 2–6)

- Pages 2–3 show **View bookmarks as thumbnails** (checked),
  **Auto delete the selected bookmarks** (unchecked),
  **Store bookmarks into .pbf files instead of Registry/INI** (unchecked),
  **Prompt before adding a bookmark** (unchecked),
  **Show bookmark list in this menu** (checked), and **Edit Bookmarks...**.
- Pages 4–6 show Bookmark Editor: Find field; Filter choices **List only files
  in current playlist** and **List only playing file**; bookmark list and
  thumbnail; **Add**, **Edit**, **Delete**, **Batch change time**, **Clear**,
  **Up**, **Down**, **Check bookmark**, **Edit Time**, **Edit Title**, and
  **Close**.
- The title choices visible on p. 5 are **Prologue**, **Opening**, **Ending**,
  and **Preview**. No bookmark list contents or time/title defaults are shown.
- Rein Player persists per-video bookmarks and retains the existing overlay
  and navigation. The editor now provides list/grid thumbnails, current-file
  or current-playlist filtering, search, name/time editing, batch time shifts,
  delete, and manual Up/Down ordering. Prompt-before-add, delete after
  jumping, optional sidecar storage, and showing current bookmarks in this
  menu are settings. The bookmark-list option defaults on and each listed item
  jumps to its saved timestamp. PotPlayer bookmark
  sections are read and written as UTF-16LE with BOM, CRLF, millisecond
  positions, `index=milliseconds*title*` records, the trailing next-index slot,
  and a final blank line. Import retains millisecond precision and duplicate
  timestamps. Existing `[PlayRepeat]` and other sections are preserved when
  updating bookmarks or A-B data; older Rein Player UTF-8 sidecars remain
  readable. Bookmark type titles remain a gap.

## Pages 7–9: Jump (to)

Page 7 shows this command list and the shortcuts printed in the menu:

| Command | Shortcut shown |
|---|---|
| Previous / Next frame | `D` / `F` |
| Previous / Next keyframe | `Ctrl+Shift+Left` / `Ctrl+Shift+Right` (dimmed in the screenshot) |
| 5 seconds backward / forward | `Left` / `Right` |
| 30 seconds backward / forward | `Ctrl+Left` / `Ctrl+Right` |
| 1 minute backward / forward | `Shift+Left` / `Shift+Right` |
| 5 minutes backward / forward | `Ctrl+Alt+Left` / `Ctrl+Alt+Right` |
| Starting point / Middle point / 30 sec. before ending | `Backspace` / `Ctrl+Backspace` / `Shift+Backspace` |
| Previous / Next / Current subtitle position | `Home` / `End` / `Ctrl+Home` |
| Jump to specified time/frame | `G` |
| Browse scenes by time intervals / markers | `Shift+Z` / `Alt+Z` |
| Browse scenes by subtitle intervals | No shortcut shown |

The menu also has **Use keyframe to jump to a time** checked. Linux now offers
previous/next keyframe actions and a Keyframes category in the Scenes browser.
For local media, timestamps are indexed with the existing `ffprobe` executable
from the `.deb`'s `ffmpeg` dependency and seeks use the active mpv, GStreamer,
or VLC backend. Network URLs are not indexed. The “scene” commands open
chapter-, marker-, subtitle-, or keyframe-indexed browsing, not generic
computer-vision scene detection. Page 8 repeats the menu state.

Page 9's **Time Jump Settings** dialog sets Left/Right to **5 sec**, Ctrl +
Left/Right to **30 sec**, Shift + Left/Right to **60 sec**, and Ctrl + Alt +
Left/Right to **300 sec**; **Jump to keyframe** is checked. These are the
values displayed in the dialog and should not be assumed to be Rein Player
defaults. Rein Player has configurable regular/big seek values and a separate
Navigator for chapters, bookmarks, subtitle cues, and keyframes. It does not
expose the PDF's exact unified shortcut matrix, cross-backend frame stepping,
absolute frame dialog, or subtitle-position shortcuts.

## Pages 10–11: Speed

- **Default/Last used** (`Z`)
- **Decrease speed** (`X`)
- **Increase speed** (`C`)
- Audio time-stretch choices: default quality, high quality (recommended),
  audio pitch shifting, and FFmpeg audio time stretching. The screenshot
  selects FFmpeg time stretching.
- **Keep playback speed changes** is checked.

The speed menu shows **Default/Last used** selected and **FFmpeg audio time
stretching** selected; the screenshot also checks **Keep playback speed
changes**. These are screenshot states, not asserted Rein Player defaults.
Rein Player supports backend rate changes at **0.25x, 0.5x, 0.75x, 1x, 1.25x,
1.5x, 1.75x, and 2x**; the speed value/index resets to 1x on a fresh process
unless persistence is enabled. Playback Settings offers mpv-only
pitch-preserving time stretching (mpv `audio-pitch-correction`) or pitch
shifting with speed.
The PDF's separate default-quality, high-quality, and FFmpeg algorithms are
not implemented; GStreamer and VLC retain their native rate behavior.

## Pages 12–15: Skip

- The submenu shows **Enable skip feature** (`Shift+grave`), **Skip Intro 0 Sec.**,
  **Skip Ending 0 Sec.**, **Skip chapter(s)**, and **Skip Setup...** (pp. 12–13).
- Skip Setup (pp. 14–15) has a master **Enable skip feature** checkbox,
  separate **Intro (at the start)** and **Ending (at the end)** checkboxes and
  time fields, a **Chapter title(s)** checkbox and semicolon-separated title
  text, and a table with Start, Length, Interval, and Storage location.
  **Add/Edit/Delete** opens Skip Interval Setup: Start time, **Reverse
  playback time**, End time, Length, and Storage location (shown as **Overall**).
- The screenshots show zero seconds in the intro/ending actions; other numeric
  field defaults and chapter-title values are not specified.
- Linux implements bounded time-based intro/outro settings, a persisted master
  skip toggle, editable custom start/end intervals, and previous/next chapter
  actions. Custom intervals seek forward to their end with start-inclusive,
  end-exclusive bounds on seek-capable backends. They use seconds, have no
  per-interval storage scope, and do not implement reverse-playback interval
  behavior. mpv uses its native chapter command, GStreamer uses chapter
  boundaries from TOC messages, and VLC uses LibVLC chapter APIs. Chapter-title
  matching remains a separate opt-in mpv Navigator setting and is not wired
  into this Skip submenu.

## Pages 16–56: Album and Playlist menu/editor (overlap)

These pages are still part of the 73-page Playback PDF, but their behavior
belongs to Album/Playlist rather than the playback transport. The visible
page-by-page sequence is:

| Page(s) | Screenshot content |
|---|---|
| 16 | Playback > Playlist root submenu: **Album**, **Playlist**, **Playback Queue**, **Add & Edit**, **Remove**, **Sort by**, **Select**, **View as**, **Playlist Settings...** |
| 17 | Album submenu: Add/Edit/Delete album, instantly play selected albums from menus, and open playlist storage folder. |
| 18 | Add/Edit Album dialog with Name and source radio choices: Internal Playlist (selected; remember positions within playlist unchecked), Local File Navigator, Remote File Navigator, and External Playlist (read-only). |
| 19 | Windows folder picker opened for the local navigator path; native chrome has no exact Linux counterpart. |
| 20 | Local File Navigator **View mode** choices: Default (navigate up the path tree), List only supported formats in the path, and List only supported formats in the path tree. |
| 21 | Remote File Navigator **Connect using** choices: FTP, WebDAV, HTTP. |
| 22 | Remote access-method choices: Auto, via WinInet API, via FFmpeg API; the latter two are Windows implementation choices, not Linux requirements. |
| 23 | External Playlist (read-only) source choices: File selection, Address input, Played items, Bookmarked items. |
| 24 | Album menu action **Open playlist storage folder** selected. |
| 25 | Windows file-manager view of the playlist storage folder. |
| 26 | Playlist submenu: Open a playlist, Save playlist as (disabled in the shown state), and Remember default playlist/recent URL items (checked). |
| 27 | Windows file picker for opening a playlist; file-type choices are Playlist files and All files. |
| 28 | Playback Queue submenu: Add to playback queue and Clear playback queue (both disabled in the screenshot state). |
| 29 | Add & Edit submenu: add files/folder/URL and all files in playing folder; edit title, open selected location, search/rename selected items, copy paths/items, paste (including below selected/recent list), move/copy files, and move selected items to top/up/down/bottom or below playing item. Many entries are dimmed because the screenshot has no active selection. |
| 30–31 | Add file(s) dialog and file filter: All supported files (selected), Video files, Audio files, Playlist files, All files. |
| 32–33 | Add folder action and Windows folder picker. |
| 34–36 | Add URL action and Open URL dialog: URL entry, store-only-entered, auto-paste clipboard, process-subtitles toggles; File URL List/Recent URL List, file-location picker, and recent-list Clear all/Delete selected. The screenshot leaves these toggles unchecked. |
| 37 | Remove submenu: remove selected/unselected/all/nonexistent/played/duplicated items; Delete files and Delete files (e.g. subtitles), with `Shift+Del` and `Shift+Ctrl+Del` shown. The first six entries are dimmed in this empty-list screenshot. |
| 38 | Sort by: Ascending order (A to Z), Descending order (Z to A), Title, Name, Extension, Size, Duration, Date, Randomly, By release date, and Sort by folder. Title and ascending are selected in the screenshot; no shortcut is clearly shown. |
| 39 | Select submenu: Select All and Invert Selection. |
| 40 | View as: List (Recommended), Thumbnails + at least 2–7 lines of details, Reload Thumbnails + Details, and Use 16:9 Thumbnail Ratio. List is selected. |
| 41 | Playlist Settings action selected. |
| 42–44 | Playlist Settings dialog and screenshots of its view-mode/dropdown and hotkey controls; p. 44 opens the custom-hotkey entry point. |
| 45–56 | Custom Hotkey dialog across Playback Queue, Add & Edit, Remove, Sort by, Select, View as, duration, and file-information action groups; key bindings shown are user-editable screenshot values. |

For p. 18 the visible remote fields are protocol, access method, Host/Root
path, port (shown as 21), username, password, SSL, UTF-8 (checked), and Passive.
The dialog's selected source is Internal Playlist in that screenshot; the
radio/checkbox states elsewhere are captures, not Rein Player defaults.

Playlist Settings (pp. 42–44) shows:

- View items as **List (Recommended)** or thumbnails with at least 2–7 lines
  of details; thumbnail position **10%**, font **Segoe UI**, size **9**.
- Show/overlay icons, numbers, extensions, durations, and tooltips; override
  thumbnails with icons.
- Remember default playlist/recent URLs; sort by folder; auto-add similar
  files; detect durations after adding; insert dragged files at drop point;
  instantly play selected albums; open external DPL files as a temporary
  album; append rather than clear; reject duplicates; move focus to main
  window on manual play; sort dropped files; support FTP/WebDAV deletion; and
  filter playlist searches.
- A Hotkeys list with Add/Delete/Edit/Up/Down controls.

The page 42 screenshot has Show/overlay icons, numbers, extensions, durations,
tooltips, Remember default playlist/recent URLs, Open external DPL files as a
temporary album, and filtered playlist search checked; other visible toggles
are unchecked. These are screenshot states, not product defaults.

Pages 45–56 show a Custom Hotkey dialog organized around Playback Queue,
Add & Edit, Remove, Sort by, Select, View as, file durations, and file
information. The examples include add/open/edit/copy/paste/reorder/delete,
sorting by name/title/extension/size/duration/date and selecting items. The
key assignments are user-customizable in the screenshot and are not treated
as Rein Player defaults. Album Settings, file pickers, and URL dialogs overlap
the Album/Favorites, Open, and Playlist owners; implement or extend them only
in those owning stages. The screenshots do not define new Playback transport
behavior.

The Linux playlist sidebar now sorts its visible listing by natural filename,
extension, duration once loaded, local file size, local modified time, or
random order, with an ascending/descending control. Directories remain first,
and unavailable metadata is placed last. This changes only the in-memory
listing; it does not persist a custom playback queue or change disk order.
The sidebar also filters its visible listing case-insensitively by displayed
name or path; it does not inspect embedded title metadata. Custom sort/search
shortcuts and title-tag/release-date sorting remain gaps. Selection mode
supports selecting visible items, selecting/inverting all visible items, and
removing selected entries from the in-memory listing only. It never deletes
the underlying file or modifies a read-only external playlist source; reload
restores removed entries. It can also remove repeated exact locations from
the current listing while keeping their first occurrence; this does not delete
files or edit the source playlist. Unavailable local absolute paths can also
be filtered from the temporary listing; remote URIs and filesystem errors are
preserved. Removing unselected entries is also available when at least one
entry is selected; it retains the selected entries without deleting files.
The overflow menu also offers Remove all after confirmation; this clears the
temporary listing and resets keyboard navigation without deleting files or
editing the source playlist. Other bulk playlist actions are still gaps.

## Pages 57–59: A-B / section repeat (overlap)

The submenu covers setting/resetting A and B, moving either point and both
points by 0.1 seconds, changing the repeat count, repeat previous/current/next
subtitle or marked sections, repeating 5 seconds behind the current point,
starting/stopping repeat, remembering the A-B list, preventing backward
navigation before A, and toggling repeat-current-section. Page 57 displays
the point bindings: set A `[`; reset A `Shift+[`; move A backward/forward by
0.1 sec `Ctrl+[` / `Alt+[`; set B `]`; reset B `Shift+]`; move B
backward/forward by 0.1 sec `Ctrl+]` / `Alt+]`; and move both points
backward/forward by 0.1 sec `Ctrl+Alt+[` / `Ctrl+Alt+]`. It also lists loop
count decrement/increment, repeat previous/current/next subtitle section,
repeat previous/current/next marked section, repeat 5 sec behind current
point, start/stop repeat, and remember A-B repeat list; not every shortcut is
reliably legible in the screenshot. The screenshot checks **Enable toggle for
repeat current section**.

Section Repeat Settings (p. 59) contains separate Subtitle Section Repeat,
Marked Section Repeat, and General A-B Section Repeat groups: Number of loop,
Repeat delay (ms), Start shift (ms), End shift (ms), Delay at the end of
repeat, and Repeat the next section when done; general A-B also has **Quick
repeat interval (ms)**, shown as 5000. The screenshot shows zero for the
loop-count fields, delays, and shifts; this is not a confirmed application
default. Existing Rein Player A-B segments support start, duration, repeat
count, optional delay, and title. Point nudges and a temporary quick-repeat
interval are now available (quick-repeat is mpv-only). Subtitle/marked-section
repeat is now available across the active playback backend. Subtitle sections
are parsed from a user-selected SRT/VTT/ASS/SSA file; marked sections reuse
saved A-B segments. Current means the cue/segment containing the playback
position; previous/next select the adjacent cue/segment. Starting section
repeat stops an active general A-B playback loop. Playback Settings now has
separate Subtitle and Marked Section Repeat groups for loop count, repeat
delay, start/end shifts, delaying at the end, and advancing to the next
section. A count of 0 is unlimited; finite counts include the initial play.
General A-B continues to use its existing per-segment loop count/delay and
point controls rather than a second global configuration. Preserve existing
segment storage and editor.

## Pages 60–62: Repeat Playback

The submenu provides **Cycle Repeat Playback**, **Disable**, **Enable: Repeat
playlist**, and **Enable: Repeat playing item**. The screenshot selects
**Disable**. This is a distinct repeat mode and is not the same as the current
playlist-end choices (show home screen or shut down).

## Pages 63–65: Seamless Playback

- Modes: **Disable (Recommended)**, **Enable: Preload Multiple Files**, and
  **Enable: Preload & Combine Multiple Files**; the screenshot selects Disable.
- Settings show a maximum of **5 files**, a preload option, stream time-shift
  enabled with **10 min**, and audio storage-location controls.
- Screenshot values are not confirmed application defaults. Combining files
  without interruption depends on codec/container/backend behavior; parity
  cannot be promised across mpv, GStreamer, and VLC.
- Rein Player offers opt-in best-effort queue transitions in mpv,
  GStreamer, and VLC: mpv queues the next eligible playlist item and reconciles
  app state after the native playlist index changes; GStreamer sets the next
  URI on the existing playbin pipeline's `about-to-finish` signal; VLC uses a
  libVLC media-list player and adopts the active-item event without reopening
  the media. VLC resume seeks are applied after the list player starts. No
  backend is switched implicitly, and gapless output is not guaranteed for
  every format, particularly with VLC's single-player queue.

## Pages 66–73: Playback Settings

These pages show the Playback Settings dialog and dropdown states, not separate
tabs. Page 66 displays the following controls (the checked state is only what
the screenshot shows):

- **Default window size** (the selected entry is 1.0x video output, with
  320x240 fields); **Operate only with the first playback at a runtime**;
  **Default window aspect ratio**; **Audio speed control**; **Speed step**
  (0.1); and **When playback failed**.
- **Process priority**; independent **Repeat video playback** and **Repeat
  audio playback** selectors plus **Shuffle video playback** and **Shuffle
  audio playback** checkboxes.
- **Open a file using worker thread** (checked); **Auto load external audio
  files** (unchecked); **Load previous/next files in play folder** (unchecked);
  **Start playback in centered window** (unchecked); **Auto rotate files based
  on metadata** (checked); **Auto retitle items based on metadata** (checked);
  **Display playback time in MS units** (unchecked).
- **Remember video playback positions** and **Remember audio playback
  positions** (unchecked); **Prevent screen saver during playback** and
  **Hide mouse cursor during playback** (checked); **Close playback when
  playlist ends** and **Send played files to Recycle Bin** (unchecked).
- **Show thumbnail previews on nav bar** (unchecked), with disabled
  **Include title of bookmark/chapter** and **Include time info** sub-options
  checked; **Show markers of bookmark/chapter** checked; **Show time info on
  tooltip** and **Pause when seeking with mouse** unchecked. The main menu's
  p. 1 **Show time info on tooltip when seeking** maps to this tooltip option.
- The screenshots also show **OK** and **Cancel**. No individual field's
  screenshot selection should be treated as the Linux product default.

The dropdown screenshots expose these exact lists:

- p. 67 **Default window aspect ratio**: Do not use (Recommended), 4:3, 16:9,
  16:10, 1.85:1, 2.35:1, Custom.
- p. 68 **Audio speed control**: Use default quality audio time stretching,
  Use high quality audio time stretching (Recommended), Use audio pitch
  shifting, Use FFmpeg audio time stretching (selected on p. 66).
- p. 69 **When playback failed**: Show error message in box and stop autoplay
  (Recommended), Show error message in OSD and continue autoplay, Show error
  message in OSD and stop autoplay.
- p. 70 **Process priority**: Low, Below Normal, Normal, Above Normal
  (Recommended, selected on p. 66), High, Realtime (Not recommended).
- p. 71 **Repeat audio playback**: Disable, Enable: Repeat playlist, Enable:
  Repeat playing item. Page 72 shows the same three options for video playback.
- p. 73 **Default window size**: Do not use, 0.5x video output size, 1.0x
  video output size, 1.5x video output size, 2.0x video output size, Fullscreen
  (Keep AR), Fullscreen (Stretch), Fullscreen (Stretch by Keeping AR), Fit to
  video aspect ratio, Maximize (No Default).

In the current Linux app, repeat applies to the current playlist/media item,
not independent audio and video streams. Playback Settings now exposes
remember-video (on by default to preserve existing behavior) and
remember-audio (off by default) position toggles, bookmark progress markers,
thumbnail preview and seek-tooltip toggles, mouse-seek pause, mpv-only
same-basename external-audio autoload, and cursor hiding. Bookmark prompt,
delete-after-jump, thumbnail/list view, and PBF sidecar choices are also
available. Independent audio/video repeat, window startup presets, exact
failure policies, screen-saver inhibition, play-folder neighbor loading, and
bookmark/chapter labels in thumbnail hover remain absent. Window sizing and
aspect/geometry controls exist elsewhere. Worker-thread, process priority, and
Recycle Bin behavior do not have a safe exact Linux equivalent; do not map
Windows priority or shell deletion to Linux process/nuke operations.

## Linux implementation notes

- Implemented with the current architecture: repeat-current/repeat-playlist,
  backend-native previous/next chapter actions, bounded intro/outro and custom
  interval skips, and best-effort same-pipeline GStreamer plus mpv playlist
  transitions. Playback speed remains available through backend rate APIs;
  mpv additionally exposes pitch-preserving and pitch-shifting modes.
- Existing behavior to preserve: basic play/pause, previous/next playlist
  item, speed stepping, seek intervals, saved playback positions, bookmarks,
  A-B segments, and playlist-end behavior.
- Shuffle has two distinct controls: playlist shuffle changes listing order,
  while the Playback menu toggle selects a random next item on completion.
  Preserve both semantics. The random-next option is persisted; playback rate
  now has a separate opt-in persistence setting and otherwise keeps its
  previous reset-on-open behavior.
- Seek thumbnails already render on progress-bar hover through the existing
  preview player. New settings control this preview and its timestamp without
  adding a second preview implementation; the default keeps both visible.
- Mouse-drag seeking can optionally pause and restore playback afterward. The
  setting defaults off to preserve the existing interaction; click-to-seek is
  unchanged.
- PotPlayer's multi-file preload/combine modes remain unsupported. VLC now
  queues the next media item with its native list player, but this does not
  guarantee gapless output. mpv offers Rubber Band and FFmpeg `atempo`
  processing in addition to pitch preservation and pitch shifting. Custom
  skip intervals can optionally skip a backward seek to immediately before
  the interval; reverse-speed playback is not implemented.
- Registry/INI storage, Windows shell dialogs, Recycle Bin and process
  priority are Windows-specific. Linux alternatives should use existing app
  storage and Linux desktop APIs only where there is a meaningful equivalent.
- Keyframe indexing reuses `ffprobe`, supplied by the existing `.deb`
  dependency on the `ffmpeg` apt package; no package dependency was added.

## Code-level gap summary

| Group | Status in Linux `.deb` | Main evidence / boundary |
|---|---|---|
| Basic transport, previous/next item, configurable regular/big seeks | Ada | Existing menu/controllers and seek preferences; does not provide the PDF's fixed shortcut matrix. |
| Jump submenu, frame/keyframe, exact-time dialog, subtitle position and scene browsers | Sebagian | Time jump/dialog, relative positions, remappable `G`, and Linux/mpv frame-step are implemented. Linux local-file keyframes are indexed by ffprobe and sought through all three backends; scene categories include chapter, bookmark, subtitle cue, and keyframe. Remote keyframe indexing and subtitle-position shortcut parity are not claimed. |
| Playback-rate step controls | Sebagian | Backend rate controls and reset/direct choices exist; persistence is opt-in. mpv offers pitch preservation, pitch shifting, Rubber Band, and FFmpeg `atempo`; GStreamer/VLC keep native rate behavior. |
| Time-based intro/outro and chapter navigation | Sebagian | Intro/outro values and per-backend chapter navigation remain; custom intervals support forward skipping and optional reverse-seek skipping. Reverse-speed playback and chapter-title matching in Skip Setup remain absent. |
| Bookmark storage and editor | Sebagian (editor expanded) | Existing per-video storage now supports file/playlist filter, search, rename, time edit, selected batch shift, delete, thumbnails, auto-delete, prompt, manual sort, and PotPlayer-format PBF read/write. An enabled-by-default menu option lists current bookmarks directly and jumps to the selected timestamp. UTF-16 fixtures cover encoding, millisecond positions, duplicate times, and section preservation; a real PotPlayer-exported file is still needed to verify external compatibility. Bookmark-type titles remain absent. |
| A-B segment playback | Sebagian | Segment duration/count/delay/title/import/export remain; temporary mpv-only quick-repeat and A/B point nudging are added. Subtitle-cue and marked-section repeat now use the shared position/seek path with persisted independent loop/delay/shift/advance settings. General A-B still uses its existing per-segment policy, not a second global settings group. |
| Playlist/current-item repeat and shuffle | Ada (with different surface) | Off/playlist/current-item repeat and persistent random-next policy work; separate stream-level video/audio repeat/shuffle are absent. |
| Seamless transition | Sebagian | Opt-in mpv, GStreamer, and VLC next-item queues are reconciled with the app playlist; VLC uses libVLC media-list playback. No multi-file preload/combine controls or universal gapless guarantee. |
| Position persistence and hover thumbnail | Sebagian | Video resume remains automatic; hover preview and timestamp now have persisted controls, default on. Audio-position persistence is absent. |
| Playback Settings parity | Sebagian | Existing repeat/skip/cursor/seamless settings are retained; thumbnail/time display and mouse-drag pause controls are added. Screen-saver inhibition and Windows-only policies remain absent. |
| Windows process/shell actions | Tidak bisa di Linux (exact parity) | Recycle Bin and Windows process-priority semantics are not portable product behavior. |
