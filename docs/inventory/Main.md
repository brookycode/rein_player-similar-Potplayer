# Inventaris screenshot PotPlayer Main

## Sumber dan cara membaca

Sumber utama: 81 berkas PNG dalam [`PotPlayer/Main/`](../../PotPlayer/Main/).
Nomor halaman di dokumen ini adalah nomor gambar satu-based dalam urutan nama
berkas (`sort -V`), sesuai penanda `HALAMAN 001`–`HALAMAN 081` dalam
[`PotPlayer/Main.txt`](../../PotPlayer/Main.txt). `PotPlayer/Main.pdf` adalah
berkas terpisah dan tidak digunakan untuk menetapkan nomor atau jumlah halaman
inventaris ini. OCR teks dipakai sebagai alat bantu pencarian; bila teks OCR
meragukan, screenshot menjadi bukti utama. Halaman menu/fitur yang juga punya
inventaris tersendiri dirujuk ke sana agar opsi tidak diduplikasi atau
dianggap sebagai fitur terpisah.

Tanda centang, radio aktif, sorotan, dan angka pada screenshot hanya
menyatakan keadaan saat gambar diambil. Itu bukan bukti nilai default
instalasi PotPlayer atau Rein Player. Nilai yang tidak terlihat dicatat
sebagai tidak diketahui.

## Menu utama (p. 2)

`>` berarti submenu. Shortcut dicatat hanya bila terbaca di screenshot.
Menu-menu yang memiliki PDF sendiri dirinci pada inventaris terkait.

| Menu/perintah | Tujuan yang terlihat/rujukan | Shortcut |
|---|---|---:|
| Navigate `>` | Navigator; lihat [`Navigate.md`](Navigate.md) | F3 |
| Open `>` | Membuka file, URL, folder, perangkat, dan sumber lain; lihat [`Open.md`](Open.md) | — |
| Tools `>` | Browser dan capture; lihat [`Tools.md`](Tools.md) | — |
| Album/Favorites `>` | Album dan favorit; lihat [`Album-or-Favorite.md`](Album-or-Favorite.md) | — |
| Close Playback | Menghentikan/menutup playback | F4 |
| Playback `>` | Transport, seek, speed, repeat, playlist; lihat [`Playback.md`](Playback.md) | — |
| Subtitles `>` | Track, gaya, sync, dan pemrosesan subtitle; lihat [`Subtitles.md`](Subtitles.md) | — |
| Video `>` | Output dan pemrosesan video; lihat [`Video.md`](Video.md) | — |
| Audio `>` | Track dan pemrosesan audio; lihat [`Audio.md`](Audio.md) | — |
| Filters `>` | Filter kustom mpv dan keterbatasan decoder; lihat [`Filters.md`](Filters.md) | — |
| Skins `>` | Pilihan skin; lihat [`Skins.pdf`](../../PotPlayer/Skins.pdf) | — |
| Misc `>` | Opsi perilaku lain; lihat [`Misc.pdf`](../../PotPlayer/Misc.pdf) | — |
| Frame Size `>` | Ukuran frame; lihat [`Frame Size.pdf`](../../PotPlayer/Frame%20Size.pdf) | — |
| Aspect Ratio `>` | Rasio aspek; lihat [`Aspect Ratio.pdf`](../../PotPlayer/Aspect%20Ratio.pdf) | — |
| Window Size `>` | Ukuran/jendela; lihat [`Window Size.pdf`](../../PotPlayer/Window%20Size.pdf) | — |
| Fullscreen (Keep AR) | Fullscreen dengan rasio aspek dipertahankan | Enter |
| Fullscreen (Stretch) | Fullscreen dengan gambar diregangkan | Ctrl+Enter |
| Preferences... | Dialog preferensi; lihat [`Preferences.pdf`](../../PotPlayer/Preferences.pdf) | F5 |
| Playlist... | Jendela playlist; lihat [`Playlist.pdf`](../../PotPlayer/Playlist.pdf) | F6 |
| Control Panel... | Panel audio, video, subtitle, dan playback | F7 |
| Playback/System Info... | Informasi playback/sistem; lihat [`System Info.pdf`](../../PotPlayer/System%20Info.pdf) | Ctrl+F1 |
| About... | Dialog informasi aplikasi | F1 |
| Exit | Keluar dari aplikasi | Alt+F4 |

Di Rein Player, F4 menutup playback, F6 membuka/menutup playlist, Ctrl+F1
membuka Playback/System Info, F1 membuka About, dan Ctrl+Enter beralih ke
fullscreen stretch; aksi tersebut dapat dipetakan ulang sesuai modifier dan
label menu mengikuti binding. Menu root kini menyediakan aksi **Fullscreen
(Keep AR)** dan **Fullscreen (Stretch)**. Stretch mengisi seluruh viewport
fullscreen; backend GStreamer dengan external video sink menolak aksi itu
dengan pesan yang jelas. Enter tetap menjalankan aksi ukuran jendela yang ada
pada konteks player, bukan dipetakan ulang ke fullscreen. F5 tetap belum
dipetakan karena belum ada dialog Preferences umum.

## Urutan screenshot dan nilai yang terlihat

| Gambar | Isi screenshot | Opsi/nilai/keadaan yang dapat dibaca |
|---|---|---|
| 1 | Jendela player saat idle | Tidak menetapkan default global. |
| 2 | Menu utama dan daftar kelompok menu | Shortcut di atas; item bersarang ditandai `>`. |
| 3 | Menu Subtitle Translation | Submenu berisi pilihan provider/bahasa; rincian provider dan keadaan pemilih ada di [`Subtitles.md`](Subtitles.md). Pilihan yang tersorot bukan default terverifikasi. |
| 4 | Submenu 2nd Subtitle | Pilihan subtitle kedua; lihat [`Subtitles.md`](Subtitles.md) untuk perilaku dan pilihan subtitle yang tumpang tindih. |
| 5–10 | Menu Charset dan Subtitle Style | Pilihan encoding/charset serta gaya subtitle; pilihan spesifik yang juga ada pada screenshot Subtitles dirinci di [`Subtitles.md`](Subtitles.md). Sorotan/centang hanya keadaan capture. |
| 11 | Menu 360° | Pilihan mode/proyeksi 360°; lihat [`Video.md`](Video.md) untuk opsi yang terbaca dan batas implementasi. |
| 12 | Menu 3D/stereoscopic | Pilihan mode video stereo; lihat [`Video.md`](Video.md). |
| 13 | Submenu output 3D/stereoscopic | Pilihan format keluaran stereo; pilihan yang aktif hanya keadaan screenshot. |
| 14 | Submenu subtitle 3D | Pilihan mode subtitle stereo; terkait inventaris [`Subtitles.md`](Subtitles.md) dan [`Video.md`](Video.md). |
| 15–18 | Control Panel: tab Audio, Video, Subtitle, Playback | Keempat tab terlihat. Ini memperlihatkan struktur panel, bukan bukti seluruh kontrol yang tersedia atau nilai default. Tab Audio dan preset equalizer dirinci di [`Audio.md`](Audio.md). |
| 19 | Tooltip tombol Shuffle playback | Menjelaskan tombol shuffle; bukan pintasan keyboard. |
| 20 | Tooltip tombol Repeat playback | Menjelaskan tombol repeat; bukan pintasan keyboard. |
| 21 | Tooltip `Set end point for playback range` | Menunjukkan kontrol titik akhir rentang playback; bukan nilai A/B default. |
| 22–24 | Player dan Control Panel dalam keadaan UI berbeda | Indikator/kontrol yang tampak adalah keadaan saat capture; tidak menetapkan preferensi awal. |
| 25–44 | Control Panel, tab Audio dan pilihan preset equalizer | Preset terlihat: `(Default)`, `Classical`, `Club`, `Dance`, `Full Bass`, `Full Bass & Treble`, `Full Treble`, `Laptop`, `Large Hall`, `Live`, `Loudness`, `Party`, `Pop`, `Reggae`, `Rock`, `Ska`, `Soft`, `Soft Rock`, `Techno`. Slider terlihat pada sepuluh band; rincian kontrol dan batas pembacaan nilai ada di [`Audio.md`](Audio.md). `(Default)` tampak dipilih; ini hanya keadaan screenshot. |
| 45 | Control Panel, tab Video | Tab Video terlihat; nilai kontrol tidak membuktikan default aplikasi. |
| 46 | Control Panel, tab Subtitle | Posisi Up/Down/Left/Right; sync Slower/Faster/Default. Kontrol yang terlihat bukan bukti nilai awal. |
| 47 | Dialog Font dari Control Panel Subtitle | Contoh font terlihat `Segoe UI`, `Bold`, ukuran `18`, warna putih, script `Western`; contoh, bukan default terverifikasi. |
| 48 | Control Panel, tab Playback | Tombol seek mundur/maju, speed Slower/Faster/Default, kolom A/B dan Undo. Angka waktu yang tampil merupakan keadaan saat capture. |
| 49 | Player dengan tooltip pada kontrol buka/tutup playlist | Tooltip mengidentifikasi kontrol playlist; tidak menunjukkan shortcut keyboard. |
| 50–51 | Jendela Playlist dan tab `Default` / `This PC` | Playlist `Default` terlihat kosong. `This PC` menampilkan Desktop, Downloads, Music, Videos, drive Windows, dan Network; drive huruf adalah UI Windows, bukan target `.deb`. |
| 52–58 | Tambah album dan pengaturan navigator | Jenis terlihat: Internal Playlist, Local File Navigator, Remote File Navigator, External Playlist (read-only). Internal memiliki opsi Remember playback positions. Local view mode: Default (Navigate up the path tree), List only supported formats in the path, List only supported formats in the path tree. Remote: FTP/WebDAV/HTTP, Auto/via Wininet API/via FFmpeg API; port `21`, SSL tidak dicentang, UTF-8 dicentang, Passive tidak dicentang pada capture. External Playlist: File selection, Address input, Played items, Bookmarked items. Isian kosong/centang hanyalah keadaan screenshot. |
| 59–60 | Tombol Sort dan submenu urutan playlist | Ascending order (A to Z) (`Ctrl+1`), Descending order (Z to A) (`Ctrl+2`), Title (`Ctrl+3`), Name (`Ctrl+4`), Extension (`Ctrl+5`), Size (`Ctrl+6`), Duration (`Ctrl+7`), Date (`Ctrl+8`), Randomly (`Ctrl+9`), Sort by folder (`Ctrl+0`), By release date (shortcut tidak terbaca). Ascending dan Title tampak dipilih pada screenshot; bukan klaim default produk. Linux menyediakan sorting tampilan nama, ekstensi, durasi yang telah dibaca, ukuran/tanggal file lokal, dan acak dengan arah naik/turun; folder tetap di atas. Pintasan remappable Ctrl+1/2 dan Ctrl+4–9 kini memilih arah/kriteria yang didukung saat konteks playlist aktif. Ctrl+3 judul metadata, Ctrl+0 sort by folder, dan tanggal rilis belum diterapkan. |
| 61 | Menu Remove pada jendela Playlist | Remove selected items (`Del`), unselected (`Ctrl+Del`), all (`Alt+Del`), nonexistent (`Ctrl+T`), played, duplicated; Delete files (`Shift+Del`); Delete files (e.g. subtitles/bookmarks) (`Shift+Ctrl+Del`). Penghapusan melalui Recycle Bin adalah perilaku Windows dan tidak otomatis berlaku di Linux. Linux menyediakan mode seleksi multi-item, select/invert semua item yang terlihat, Remove selected, Remove unselected, Remove all, Remove duplicate entries, dan Remove unavailable local items; semuanya hanya mengubah daftar sementara di memori, bukan file atau sumber album/playlist. `Del`, `Ctrl+Del`, dan `Alt+Del` remappable serta hanya aktif dalam konteks playlist saat mode seleksi aktif; Remove all meminta konfirmasi. `Shift+Del` tetap memakai aksi delete-current-and-skip yang sudah ada, bukan implementasi baru penghapusan via Recycle Bin. Penghapusan duplikat memakai lokasi sama persis dan mempertahankan kemunculan pertama; pemeriksaan item hilang hanya memeriksa path absolut lokal dan melewati URI. `Ctrl+T` remappable untuk Remove unavailable local items. Aksi penghapusan file subtitle/bookmark Windows dan Recycle Bin tidak ditambahkan. |
| 62 | Menu Add/Edit playlist | Add file(s) (`Ctrl+I`), Add folder (`Ctrl+O`), Add URL (`Ctrl+U`), Add all files in the playing folder, Edit title (`Ctrl+E`), Open file location (`Ctrl+F`), Search title and filenames (`Ctrl+S`), Rename filename (`Ctrl+M`), Copy path (`Ctrl+Alt+C`), Copy (`Ctrl+C`), Paste (`Ctrl+V`), Paste below selected item (`Ctrl+Shift+V`), Paste recent items list (`Ctrl+Alt+V`), Move file(s) (`Shift+M`), Move file(s), e.g. subtitles/bookmarks (`Ctrl+Shift+M`), Copy files (`Shift+C`), Copy files, e.g. subtitles/bookmarks (`Ctrl+Shift+C`), dan pemindahan urutan: ke atas (`Ctrl+Home`), satu halaman ke atas (`Ctrl+PgUp`), naik (`Ctrl+Up`), turun (`Ctrl+Down`), satu halaman ke bawah (`Ctrl+PgDn`), ke bawah (`Ctrl+End`), di bawah item yang sedang diputar (`Ctrl+Ins`). Sebagian aksi tampak nonaktif karena tidak ada item terpilih. Linux menyediakan pencarian segera pada nama/lokasi tampilan, bukan metadata judul; shortcut Ctrl+S dan aksi bulk lainnya belum ada. |
| 63–67 | Toolbar playlist dan tooltip | Tombol pindah item ke bawah, naik, pertama/terakhir, dan pencarian terlihat/ditunjuk; screenshot tooltip menyebut `Move to last`, `Move down`, `Move up`, dan `Move to first`. Tidak ada pintasan tambahan yang terbaca pada tooltip ini. |
| 68–81 | Playback aktif, toolbar, tooltip, dan pilihan stream/subtitle | Tooltip mengidentifikasi Play (68), Stop (69), seek backward/previous (70), seek forward/next (71), Open file (72), posisi/status stream (73–74), Select stream (75), menu subtitle (76), tombol 360° (77), 3D (78), browser/chat (79), playlist (80), dan Control Panel (81). Screenshot memperlihatkan contoh media/stream; keadaan ini tidak menetapkan dukungan codec atau resolusi sebagai default. |

## Dialog/kelompok menu terkait dan default

- **Control Panel (F7):** tab Audio, Video, Subtitle, Playback (pp. 15–18,
  25–48). Daftar preset dan keadaan yang ditampilkan ada pada tabel di atas. Angka,
  pilihan radio, posisi slider, dan contoh font tidak dapat dianggap default
  pabrik tanpa bukti terpisah.
- **Playlist (F6):** tab `Default` dan `This PC`, tambah tab, toolbar pindah/
  tambah/hapus/sort/cari, operasi add/edit/remove, serta pengurutan (pp. 50–63).
  Screenshot playlist awal kosong.
- **Album:** dialog tambah/edit menunjukkan tipe internal, local, remote, dan
  external playlist beserta opsi navigator (pp. 52–58). Detail pengelolaan
  favorit ada di [`Album-or-Favorite.md`](Album-or-Favorite.md); dialog Open
  remote di Linux dirinci di [`Open.md`](Open.md).
- **Full menu dari gambar 2:** halaman detail tiap kelompok terdapat di
  screenshot/PDF pendamping; indeks beserta status implementasi Linux ada di
  [`../FEATURE_GAP.md`](../FEATURE_GAP.md).

## Pemeriksaan terhadap target Linux `.deb`

- Menu Rein Player disusun di
  [`menu_items.dart`](../../lib/features/settings/views/menu/menu_items.dart).
  Saat ini ada Navigate, Open, Album/Favorites, Tools, Playback, Video,
  Control Panel, Subtitles, Audio, Filters, Window Size, Preferences, Playlist,
  Fullscreen (Keep AR/Stretch), Playback/System Info, About, dan Exit. Root
  **Skins**, **Misc**, **Frame Size**, dan **Aspect Ratio** belum hadir sebagai
  kelompok tersendiri; implementasinya ditahan untuk tahap menu masing-masing.
  Fungsi yang tumpang-tindih dengan Video > Geometry/Effects tidak boleh dibuat
  ulang.
- [`control_panel_modal.dart`](../../lib/features/settings/views/control_panel_modal.dart)
  menyediakan empat tab Audio, Video, Subtitle, Playback; tab memakai
  controller fitur yang ada, termasuk EQ 10-band/preset, track/output audio,
  kontrol warna video, subtitle, seek/speed, dan A-B. Kontrol yang belum ada
  jangan diduplikasi sebagai state baru.
- Playlist/album, navigator lokal/remote, sort/filter, seleksi dan penghapusan
  item dari daftar sementara sudah ada. Sorting berdasarkan title metadata,
  folder, release date, urutan antrean persisten, serta sejumlah aksi bulk pada
  screenshot masih merupakan gap, bukan alasan untuk mengganti model playlist.
- Pintasan default aplikasi tidak identik dengan PotPlayer. F3 membuka
  Navigator; F4/F6, Ctrl+F1, F1, F7, dan Ctrl+Enter kini menjalankan aksi menu
  terkait dan dapat dipetakan ulang. Shortcut stretch tetap memerlukan Ctrl dan
  tidak mengambil alih Enter, yang masih menjalankan aksi ukuran jendela pada
  konteks player. F5 tetap tidak memiliki dialog Preferences umum.
  Ctrl+Alt+F1/F4 capture tetap memakai modifier terpisah.
- Untuk uji manual `.deb`: buka video dengan rasio non-16:9, pilih **Fullscreen
  (Keep AR)** lalu **Fullscreen (Stretch)** dan pastikan viewport penuh terisi
  serta rasio gambar memang berubah hanya pada mode Stretch. Tekan Ctrl+Enter
  lagi atau Escape untuk keluar; pastikan Enter tetap memaksimalkan/memulihkan
  jendela dalam konteks player dan Ctrl+Enter tidak mengambil Enter di kolom
  teks. Ulangi pada mpv dan GStreamer/VLC dengan Flutter texture; GStreamer
  external sink harus menampilkan pesan unsupported tanpa mengubah mode.
- `.deb` memakai dependency apt yang telah dinyatakan di
  [`dist/deb/DEBIAN/control`](../../dist/deb/DEBIAN/control). Tahap Main ini
  tidak menambahkan dependency apt baru.
  Kelayakan perilaku yang khusus Windows
  (misalnya drive huruf, Wininet, Recycle Bin, DirectShow/VMR/EVR, atau
  binary skin PotPlayer) tidak berarti API tersebut akan ditiru pada Linux;
  gunakan alternatif Linux yang jelas hanya jika ada manfaat dan backend
  mendukungnya.
