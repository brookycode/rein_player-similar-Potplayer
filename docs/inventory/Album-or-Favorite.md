# PotPlayer `Album or Favorite.pdf` inventory

## Source and scope

[`PotPlayer/Album or Favorite.pdf`](../../PotPlayer/Album%20or%20Favorite.pdf)
has 7 screenshot pages. The screenshots show the Windows PotPlayer UI and
native Windows dialog chrome. Their captured states establish visible menu
labels and dialog controls, but not factory defaults unless a control state
is visibly selected or disabled.

This inventory is limited to the Linux `.deb` implementation. Windows menu
chrome and Windows-only "This PC"/native picker appearance are not reproduced
exactly. Linux uses GTK/file-picker dialogs and the existing Rein Player album,
file, and URL/history architecture.

## Page 1: Album/Favorites menu

The page shows the main PotPlayer menu and the **Album/Favorites** submenu.

| Menu/submenu item | Shortcut shown | Captured state | Linux `.deb` status |
|---|---:|---|---|
| Album/Favorites | None | Submenu opened | Implemented; [`menu_items.dart`](../../lib/features/settings/views/menu/menu_items.dart) builds the menu. |
| Default | None | Selected/highlighted album entry; represented by a blue dot | The app has a protected `Default` internal album. It is not exposed as a separate submenu row, but album selection/loading is implemented. |
| This PC | None | Normal entry | No exact Windows "This PC" branch. Rein Player's existing local file navigator/album UI is the Linux equivalent. |
| Add Current Item to Favorites | Alt+Insert | Disabled because no media is playing | Implemented; enabled or executes only when a current media item exists. |
| Add Current Folder to Favorites | Ctrl+Insert | Disabled because no media is playing | Implemented for local files; refuses URI/network/empty locations. |
| Edit Favorites... | None | Normal entry | Implemented with `EditFavoritesModal`. |

The disabled state on page 1 is a media-state condition, not a default setting.
No favorite entries are visible in the screenshot.

## Page 2: highlighted Edit Favorites entry

The page repeats the Album/Favorites submenu and highlights **Edit Favorites...**
as the active menu row.

| Observed item | Result |
|---|---|
| Edit Favorites... | Opens the Favorites Editor; no shortcut is shown. |
| Add Current Item to Favorites | Remains `Alt+Insert` and is disabled without current media. |
| Add Current Folder to Favorites | Remains `Ctrl+Insert` and is disabled without current media. |

This is a submenu-state screenshot, not a second independent menu.

## Page 3: Favorites Editor

The page shows an empty Favorites Editor dialog.

| Control/column | Screenshot state | Visible behavior | Linux `.deb` status |
|---|---|---|---|
| Title | Column header | Favorite display name | Implemented. |
| Path | Column header | File/folder/URL location | Implemented; URL and local paths are shown. |
| Add file(s)... | Enabled when dialog is open | Opens a multi-file picker | Implemented for `file_picker`; no duplicate entry is added. |
| Add folder... | Enabled when dialog is open | Opens a folder picker | Implemented. |
| Add URL... | Enabled when dialog is open | Opens the favorite Add URL dialog | Implemented with file/recent history, history actions, clipboard paste, URL-history settings, and optional remote-subtitle mode. |
| Delete | Visible | Removes the selected favorite | Implemented as staged local deletion until OK. |
| Edit... | Visible | Renames the selected favorite | Implemented. |
| Up | Visible | Moves the selected favorite earlier | Implemented. |
| Down | Visible | Moves the selected favorite later | Implemented. |
| Add to playlist | Visible | Adds the selected favorite to the current playlist | Implemented immediately to the staged current playlist content; canceled editor changes do not roll back that playlist action. |
| Play | Visible | Plays the selected favorite | Implemented for local files, folders, and URI favorites. |
| OK | Bottom action | Applies staged editor changes | Implemented. |
| Cancel | Bottom action | Discards staged editor changes | Implemented for favorite data; the separate Add to playlist action is not reverted. |
| X/close | Window control | Dismisses the dialog | Implemented as cancellation. |

The list is empty in the screenshot, so no initial entries or selection can be
claimed as a PotPlayer default.

## Page 4: Add file(s) picker

The Windows native file picker shows a multi-selection dialog.

| Visible choice | State |
|---|---|
| All supported files | Selected/highlighted |
| Video files | Listed |
| Audio files | Listed |
| Playlist files | Listed |
| All files (*.*) | Listed |
| Open | File selection action |
| Cancel | Dismissal action |

Linux implementation status:

- Multi-file selection and all five filter groups (All supported, Video,
  Audio, Playlist, and All files) are implemented through `file_picker`.
  `FavoriteFileFilter` reuses Rein Player's supported media-extension lists.
- The filter choice is shown before opening the native picker; GTK/KDE picker
  chrome and labels are not reproduced exactly. All files intentionally has no
  extension restriction.
- Duplicate favorite locations are not added. Native picker cancellation or an
  empty result leaves the staged favorite list unchanged.
- No WebKit or separate system package is required.

## Page 5: Add folder picker

The page shows **Please select a folder!** and **Select Folder** / **Cancel**.

| Control | State |
|---|---|
| Folder tree/navigation | Windows-native sample view |
| Folder: text field | Empty |
| Select Folder | Enabled action in the screenshot |
| Cancel | Dismisses picker |

Linux implementation status:

- `file_picker.getDirectoryPath()` opens the platform folder picker.
- An empty or canceled selection is ignored.
- The chosen folder is staged as a `favoriteFolder` using its basename as title.

## Page 6: Add URL dialog, File URL List

The page shows **Open URL** and **Favorites Editor** underneath.

| Control/option | Screenshot state | Linux `.deb` status |
|---|---|---|
| Open URL title | Dialog title | Implemented in the separate main Open URL dialog; the Favorites URL subdialog currently uses a smaller variant. |
| Input/help text | No entered URL; example `https://www.kakao.com/test.mp3` | Implemented with validation and a generic example. |
| Store only entered URLs (prevents storing URLs played in playlist) | Unchecked | Implemented in the favorite Add URL dialog and persisted URL-history settings. |
| Auto paste URLs from clipboard | Unchecked | Implemented in the favorite Add URL dialog and persisted URL-history settings. |
| Process subtitles | Unchecked | Implemented as an optional mpv-only remote-subtitle mode saved with the favorite. |
| File URL List / Recent URL List | File URL List selected | Implemented as a file/recent segmented history selector. |
| Radio.asx | Visible sample file in the URL-list combobox | No PotPlayer fixture/provider is assumed. This is a screenshot state only. |
| Open file location | Shown for a selected file URL | Implemented for a selected local file URL. |
| Title/URL columns | Header shown | The Linux dialog uses a history dropdown rather than a separate grid with these columns. |
| OK | Opens/accepts the URL | Adds the URL as a staged favorite in the editor. |
| Cancel | Dismisses dialog | Implemented. |

No URL is entered and no history row is shown, so the screenshot establishes
no default URL or provider.

## Page 7: Recent URL List

The page repeats the URL dialog with **Recent URL List** selected.

| Control/option | Screenshot state | Linux `.deb` status |
|---|---|---|
| Recent URL List | Selected | Implemented in URL/history filtering. |
| Clear all | Visible | Implemented in the favorite Add URL dialog. |
| Delete selected | Visible | Implemented for the selected history entry. |
| File/recent switch | Main switch remains visible | Implemented as the segmented file/recent history selector. |
| Other URL options | Same checkbox states as page 6 | Remember history, store-only-entered, clipboard paste, and process-subtitles controls are available; screenshot check states are not treated as Linux defaults. |

The list is empty, so no prior URL/default/recent entry is established.

## Consolidated gap assessment

| Feature | Assessment | Evidence and note |
|---|---|---|
| Album/Favorites menu group | Ada/Sebagian | Group and Alt+Insert/Ctrl+Insert/Edit entries exist. "Default" is represented by an internal album rather than a submenu row; "This PC" is not reproduced literally. |
| Add Current Item to Favorites | Ada | `addCurrentItemToFavorites()` and keyboard/menu wiring exist. |
| Add Current Folder to Favorites | Ada | `addCurrentFolderToFavorites()` exists and rejects remote schemes. |
| Favorites Editor data model | Ada | File/folder/URI favorites use `AlbumType.favoriteItem` or `favoriteFolder`, persist via `replaceFavorites()`, and survive storage. |
| Add files/folders | Ada | Multi-file and folder pickers exist. Add file(s) provides All supported, Video, Audio, Playlist, and All files Linux filters. |
| Add URL favorite | Ada | URL validation, staged favorite creation, URL/file history, open location, delete/clear, clipboard paste, history settings, and optional remote-subtitle mode saved with the favorite are implemented. |
| Edit/delete/reorder | Ada | Rename, staged delete, and Up/Down actions exist. |
| Add to playlist / Play | Ada | Both actions exist for files, folders, and URI items. |
| OK/Cancel staged editing | Ada | OK replaces favorites; Cancel closes without replacement. |
| URL history behavior | Ada | Main Open URL and Favorite Add URL provide file/recent filtering, open-location for local file URLs, delete/clear actions, and history settings. Favorite Add URL also stores the optional mpv-only process-subtitles mode with the favorite. |
| Default album/This PC | Ada/Sebagian | Default album is protected and loadable. Linux local navigation replaces exact Windows This PC behavior. |
| Exact Windows native picker chrome | Tidak bisa di Linux | Native behavior is provided by `file_picker`/GTK, not Windows dialog emulation. |
| Windows-only favorites provider or COM integration | Tidak bisa di Linux | No PotPlayer/Windows provider is identified or required; existing storage and URI/local paths are used. |

## Dependencies

No new apt package is expected for the existing feature set:

- `file_picker` supplies Linux file/folder dialogs.
- Existing URL history uses `GetStorage`/`SettingsController`.
- Existing remote-subtitle loading uses the current mpv/subtitle path.
- `url_launcher` supplies **Open file location** in both URL dialogs and
  requires no additional apt package for its desktop launch mode.
