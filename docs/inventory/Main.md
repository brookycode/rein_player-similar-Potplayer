# Inventaris PotPlayer - Main

Sumber: `PotPlayer/Main.pdf`

- Jumlah halaman: 81
- Format halaman: tangkapan layar
- Metode: seluruh halaman dirender, OCR dilakukan pada semua halaman, dan halaman menu/dialog utama diperiksa sebagai gambar

## 1. Menu dan panel utama

Halaman referensi: 2-18, 68-76.

Menu top-level yang terlihat atau diindikasikan:
- Navigate
- Open
- Tools
- Album/Favorites
- Close Playback
- Playback
- Subtitles
- Video
- Audio
- Filters
- Skins
- Frame Size
- Aspect Ratio
- Window Size
- Playlist
- Bookmarks
- A-B Loop Segments
- About
- Exit

Implementasi pada menu aplikasi saat ini berada di `lib/features/settings/views/menu/menu_items.dart`.

## 2. Menu Subtitle pada Main

Halaman: 3-10, 76.

Menu/submenu yang terlihat:
- Load Subtitle
- Add Subtitle
- Combine Subtitle
- Cycle Subtitle
- Cycle 2nd Subtitle
- 2nd Subtitle
- Swap primary and secondary subtitles
- Subtitle Translation
- Subtitle Charset
- Show/Hide Subtitle

Pintasan yang terlihat:
- Load Subtitle: `Alt+O`
- Cycle Subtitle: `Alt+L`
- 2nd Subtitle: `Ctrl+Alt+L`

Status di repo:
- Load/Add/Disable dan subtitle browser/translation/Whisper tersedia.
- Combine subtitle, swap primary/secondary, pilihan charset, dan cycle track belum seluruhnya tersedia sebagai aksi terpisah.

## 3. Mode 360 dan 3D

Halaman: 11-14.

360 video:
- Disable 360 Video Mode
- Always Enable 360 Video Mode
- Auto enable 360 Video Mode
- Projection mode
- Equirectangular
- Dual Fisheye
- Cubemap
- Equi-Angular Cubemap 3:2 Mono 2D
- Equi-Angular Cubemap 2D Stereo 3D
- Limit to 180 degree
- Display 360 camera angles

3D:
- Built-in H.264 MVC 3D decoder
- Individual view SBS
- Synthesized view TAB/SBS full/half resolution
- 3D input: SBS, TAB, Original
- 3D output: 2D left/top, 2D right/bottom, row interleave, column interleave, anaglyph Red/Cyan, Green/Magenta, Yellow/Blue, grayscale/colored/dubois, stereoscopic Windows native 3D
- 3D video mode settings
- Stereo 3D subtitle mode/settings
- Auto determine 3D mode

Status di repo:
- Stereo 3D format terpisah tersedia melalui dialog dan filter libavfilter.
- H264 MVC native Linux tidak memiliki backend yang setara dengan H.264 MVC PotPlayer Windows.
- 360 video belum memiliki dialog/projection mode terpisah di kode.

## 4. Control Panel

Halaman: 15-49.

Tab control panel:
- Audio
- Video
- Subtitle
- Playback

Tab Audio yang terlihat:
- Equalizer
- Techno preset
- Volume
- Balance
- Audio delay/sync

Tab Video yang terlihat:
- Brightness
- Contrast
- Hue
- Saturation
- Sharpen
- Soften
- Deblock
- Gradual Denoise
- Denoise
- Temporal noise reducer
- Warpsharp
- Deband

Tab Subtitle yang terlihat:
- Font
- Size
- Sync slower/faster/default
- Subtitle position
- Translation controls

Tab Playback yang terlihat:
- Seek
- Speed slower/faster/default
- A-B loop controls
- Undo

Nilai default yang terlihat:
- Equalizer default
- Video controls default/neutral
- Subtitle sync default
- Playback speed default
- A-B loop start/end mulai dari 00:00:00

Status di repo:
- `ControlPanelModal` saat ini hanya dialog stub berjudul Control Panel dengan tombol Close.
- Pengaturan Video, Subtitle, Seek, Audio Track, dan beberapa A-B loop tersedia di controller/modal terpisah.
- Equalizer, Techno preset, video effects lengkap, subtitle sync panel penuh, dan kontrol playback panel belum digabungkan ke satu control panel di repo.

## 5. Font dialog

Halaman: 47.

Dialog `Font`:
- Font
- Font style
- Size
- Strikeout
- Underline
- Color
- Script
- Contoh teks

Nilai yang terlihat:
- Segoe UI
- Bold
- Size 18
- Putih
- Script Western

Status di repo:
- Subtitle font/settings tersedia di `SubtitleSettingsModal`, dengan font, size, position, color, background, outline, dan alignment.

## 6. Playlist

Halaman: 50-67.

Playlist header yang terlihat:
- Default
- PotPlayer
- Tab/filter
- Sorting ascending
- A-Z
- Add
- Delete
- Sort
- Search
- Column/detail view
- Subtitle list context

Dialog Add/Edit Album:
- Name
- Remember playback positions within playlist
- Internal Playlist
- Local File Navigator
- Remote File Navigator
  - FTP
  - WebDAV
  - HTTP
  - Host/root path
  - Port
  - Username
  - Password
  - SSL
  - UTF-8
  - Passive
- External Playlist read-only
  - File selection
  - Address input
  - Played items
  - Bookmarked items
- View mode
  - Default: Navigate up the path tree
  - List only supported formats

Status di repo:
- Add/Edit Album tersedia.
- Internal playlist, local file navigator, remote file navigator, external playlist tersedia sebagai model/controller.
- Remote FTP/WebDAV/HTTP belum dibuktikan sebagai koneksi penuh oleh file yang ada.
- Remember playback positions, album sorting, loading behavior, playlist type, dan playlist sidebar tersedia sebagian.

## 7. Playback controls

Halaman: 68-81.

Kontrol yang terlihat:
- Play/Pause
- Stop
- Previous/Next
- Seek bar
- Volume
- Subtitle menu
- Context menu
- Bookmark/A-B loop control
- Control panel
- Playback speed
- Window/frame controls

Pintasan/code yang diverifikasi:
- Play/Pause: Space
- Enter: maximize/toggle window dalam konteks pemutar
- Escape: fullscreen/toggle window handler
- Arrow Left/Right: seek
- Shift+Arrow Left/Right: big seek
- Arrow Up/Down: volume atau playlist navigation berdasarkan konteks
- M: mute
- H: toggle subtitle
- P + Ctrl: toggle playlist
- D + Ctrl: developer log
- K + Ctrl: keyboard bindings
- X/C: speed down/up
- Page Up/Page Down: track navigation
- B: bookmark operations dengan modifier
- L: A-B loop operations dengan modifier
- E + Ctrl+Shift: export PBF

Status di repo:
- Fungsi tersebut ada pada `KeyboardPreferencesController` dan `KeyboardController`.
- Beberapa aksi PDF belum memiliki binding atau handler sesuai:
  - banyak shortcut subtitle di PDF tidak semua ada
  - pemetaan Escape/Enter tidak identik seluruh PDF
  - shortcut paket/OS dapat berbeda pada Wayland/Linux

## 8. About dan Exit

Halaman: bagian menu utama.

- About membuka dialog informasi aplikasi.
- Exit menutup window.

Status di repo:
- About dan Exit tersedia.
- `Close Playback` hanya stop player; tidak selalu menutup window.
