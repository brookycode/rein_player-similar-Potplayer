# PotPlayer Playlist inventory

## Evidence and scope

Primary evidence is the 16 PNGs in [`PotPlayer/Playlist/`](../../PotPlayer/Playlist/), in natural filename order (`sort -V`). [`PotPlayer/Playlist.txt`](../../PotPlayer/Playlist.txt) carries sequential markers `HALAMAN 001`–`016`, one per image. Counts come from the screenshot folder, not a PDF. The captured Windows/Explorer fields and current selections are not verified Linux behavior or factory defaults. Several later OCR pages contain mostly desktop chrome; the visible screenshots were used to distinguish the playlist panel and album forms.

## Page coverage

| Screenshot page(s) | Visible content |
|---|---|
| 1–2 | Desktop/player context and opening the Playlist window. |
| 3–4 | Playlist panel with **Default** / **This PC** tabs, selected media row, and bottom controls. |
| 5–9 | **Add/Edit Album** form, folder picker, and expanded local, remote, and external-playlist settings. |
| 10–11 | Playlist panel in a later desktop capture; **Default** and **This PC** views, with the visible This PC location list. |
| 12–16 | Later album-form states: local view-mode choices, Windows folder chooser, remote protocol/connection method choices, and external-playlist source choices. |

Every page from 1 through 16 is represented. The page labels refer to the `sort -V` order of PNG filenames, not to a PDF.

## Visible controls, values, and shortcuts

The playlist panel has **Default** and **This PC** tabs, a `+` tab control, move-up/move-down style buttons, **ADD**, **DEL**, **SORT**, and search. A selected media row shows a duration of `00:23:49` in one capture; this is sample content, not a playlist default. The This PC list shows Desktop, Downloads, Music, Videos, Windows Server `(C:)`, `(D:)`, and Network. Drive letters, Windows Server naming, Explorer, and Recycle Bin are Windows capture details, not Linux requirements.

**Add/Edit Album** presents a Name field and four album types:

| Album type | Visible options and capture state |
|---|---|
| Internal Playlist | **Remember playback positions within playlist** is shown unchecked/disabled in the displayed form. |
| Local File Navigator | Folder path and browse button; view-mode choices **Default (Navigate up the path tree)**, **List only supported formats in the path**, and **List only supported formats in the path tree**. |
| Remote File Navigator | **Connect using** FTP, WebDAV, or HTTP; connection method choices include **Auto**, **via Wininet API**, and **via FFmpeg API**. Host/root path, port, username, password, SSL, UTF-8, and Passive fields are visible. The FTP capture shows port `21`, UTF-8 checked, SSL and Passive unchecked, and blank host/credential fields. |
| External Playlist (read-only) | Source choices **File selection**, **Address input**, **Played items**, and **Bookmarked items**. The external-playlist album is explicitly labeled read-only. |

The forms also show **ADD**, **DEL**, **SORT**, OK/Cancel, and folder-picker actions. OCR sometimes misreads protocol labels and checkbox glyphs; where the image state is not legible, no state is claimed. The enclosing player menu shows **Playlist...** with `F6`; no shortcut is shown for individual Add/Edit Album fields or the panel's add/delete/sort buttons.

## Linux `.deb` status and safe adaptation

- **Current status:** Playlist management is already a substantial Linux feature. `lib/features/playlist/views/add_playlist_modal.dart` models **Internal Playlist**, **Local File Navigator**, **Remote File Navigator**, and **External Playlist**; `playlist_sidebar.dart` and the album controllers provide the app's sidebar/content model. This inventory does not imply the PotPlayer panel is missing wholesale.
- **Safe plan:** Reuse the current album/playlist model and native Linux path picker. Treat external lists as read-only imports, validate their sources, and keep remote credentials and protocols explicit; do not add support claims for Wininet/Windows APIs. Preserve the active playlist on cancel and avoid destructive filesystem operations unless separately confirmed. Do not expose Windows drive letters or Explorer folders on Linux.
- **Gap/feasibility:** The screenshots include Windows-specific navigator modes, FTP API choices, Windows shell file dialogs, and UI controls that are not identical to the existing responsive Flutter sidebar. Portable list, tab, and search behavior is feasible; exact skin/layout parity is not required.
- **Implemented Linux gaps:** Playlist sorting, search, selection, bulk remove,
  selected-item custom reordering, persistent item order for internal/default
  playlists, adding local files/folders, copying selected locations, and
  renaming playlist tabs are implemented. The existing load behavior, playlist
  type, shuffle, and end-of-playlist settings remain available in the Playlist
  menu. External and remote lists remain read-only.
- **Validation:** Flutter 3.50.4 validation passed with 357 tests serial,
  analysis with no warnings/errors, Linux release build, and `.deb` package
  build. Manual GUI validation remains for drag sizing and X11/Wayland
  playlist interactions.
- **Complexity / priority:** Medium complexity for incremental playlist UX; high user-facing priority, with existing Linux behavior retained as the baseline.
- **Proposed apt dependencies:** None.
