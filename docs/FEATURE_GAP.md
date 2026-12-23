# PotPlayer Feature Gap

## Subtitles

| Fitur | PDF dan halaman | Ada/sebagian/belum/tidak bisa di Linux | Bukti di kode | Cara implementasi | Kesulitan | Prioritas |
|---|---:|---|---|---|---|---|
| Copy current subtitle to clipboard | Subtitles.pdf 92, 95 | Ada | `SubtitleController.copyCurrentSubtitleToClipboard` dan menu Subtitles; commit `feature/subtitles-copy-current` | Menyalin isi subtitle eksternal yang sudah dimuat ke clipboard sistem dan menampilkan notifikasi | Rendah | P2 |
| Add/Select Subtitles | Subtitles.pdf 2-5, 92 | Ada | `SubtitleController.loadSubtitle` dan menu Subtitles | Dukungan SRT, VTT, ASS, SSA sudah tersedia | Rendah | P0 |
| Show/Hide Subtitle | Subtitles.pdf 92 | Ada/sebagian | `SubtitleController.toggleSubtitle`; belum ditambahkan sebagai item menu dengan label Show/Hide | Sinkronkan state menu dengan toggle dan pintasan | Rendah | P1 |
| Browse/Edit/Sync Subtitles | Subtitles.pdf 93-123 | Belum | Tidak ada browser/editor subtitle di repo | Tambahkan browser cue, sinkronisasi, pencarian, dan penyimpanan | Tinggi | P1 |
| Subtitle font/style | Subtitles.pdf 14-20, 85-91 | Ada/sebagian | `SubtitleStylingController`, `SubtitleSettingsModal` | Selesaikan outline, letter spacing, scale, ASS/SSA libass dan opsi rendering Linux | Sedang | P1 |
| Adjust Subtitle Sync | Subtitles.pdf 21-26 | Belum | Tidak ada offset sinkronisasi subtitle di kode | Gunakan MPV/subtitle delay dan simpan offset per pemutaran | Sedang | P1 |
| Language/track priority | Subtitles.pdf 25-26 | Belum | Pemilihan `SubtitleTrack.auto()` belum memiliki preferensi bahasa/track | Tambahkan konfigurasi preferensi dan pemilihan track embedded/external | Sedang | P1 |
| Subtitle fade/3D/location | Subtitles.pdf 30-32 | Sebagian/tidak bisa langsung | Tidak ada pengaturan fade/3D/storage folder | Fade dan lokasi penyimpanan dapat ditambahkan; mode 3D spesifik Windows perlu penyesuaian Linux/MPV | Tinggi | P3 |
| Subtitle uploader | Subtitles.pdf 34-35 | Belum | Tidak ada integrasi upload subtitle | Membutuhkan provider API, autentikasi, metadata video, dan ketentuan layanan | Tinggi | P3 |
| Subtitle search providers | Subtitles.pdf 36-45 | Sebagian | Hanya OpenSubtitles belum terlihat sebagai integrasi lengkap di repo | Integrasi provider terpisah; API Napisy24/Podnapisi/SubDL/Titlovi/YSUB perlu verifikasi akses dan akun | Tinggi | P2 |
| Subtitle downloader | Subtitles.pdf 41-42 | Belum | Tidak ada dialog downloader | Tambahkan pencarian, daftar hasil, preview, penyimpanan dan filter bahasa | Tinggi | P2 |
| Subtitle translation | Subtitles.pdf 46-58 | Belum | Tidak ada engine terjemahan subtitle | Integrasi backend API/lokal terpisah; rahasiakan API key dan hindari pengiriman teks tanpa persetujuan | Tinggi | P2 |
| LibreTranslate | Subtitles.pdf 50-53 | Belum | Tidak ada backend | Endpoint self-hosted dengan Argos; dependensi apt/pip tidak didefinisikan oleh app | Tinggi | P3 |
| LM Studio translation | Subtitles.pdf 50-53 | Belum | Tidak ada klien API lokal | Tambahkan endpoint OpenAI-compatible dan konfigurasi server lokal | Sedang | P3 |
| Create subtitles with Whisper | Subtitles.pdf 60-83 | Belum | Tidak ada Whisper/runtime di repo atau paket deb | Integrasi CPU-only terpisah; model dan binary perlu unduhan; paket apt tambahan harus dideklarasikan | Tinggi | P2 |
| Faster-Whisper | Subtitles.pdf 66-69 | Tidak bisa langsung sebagai backend Linux bawaan | Tidak ada integrasi/runtime | Runtime Python terpisah, bukan apt dependency bawaan; menambah paket Python dan model berat | Tinggi | P3 |
| Whisper Vulkan/BLAS/CUDA | Subtitles.pdf 74-81 | Sebagian di upstream; tidak di build saat ini | Paket saat ini CPU-only | Tambahkan varian build Linux bila diperlukan; Vulkan memerlukan driver/user stack, CUDA memerlukan stack NVIDIA | Tinggi | P3 |
| Whisper model generic `large` | Subtitles.pdf 68, 81 | Ada sebagaimana arahan implementasi | Belum ada file model pilihan di repo | Memetakan `large` ke `large-v3`; kecilkan risiko memilih model lama | Rendah | P2 |
| Subtitle processing settings | Subtitles.pdf 85-91 | Sebagian | Styling aktif sebagian; tidak ada semua opsi rendering | Tambahkan libass/display engine, HTML tags, border style, smooth output sesuai kemampuan MPV/Linux | Sedang | P2 |
