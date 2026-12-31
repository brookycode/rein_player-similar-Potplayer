# PotPlayer Audio inventory

## Sources and scope

- Source: [`PotPlayer/Audio.pdf`](../../PotPlayer/Audio.pdf)
- Pages: 67
- Method: PDF rendered locally at 120 dpi, OCR checked against the screenshots,
  with key pages inspected directly. The PDF has no reliable text layer.
- Status in this document: page contents and visible selections are recorded
  exactly as captured. A highlighted/checked/recommended item is screenshot
  state, not necessarily a PotPlayer or Rein Player default.

## Per-page inventory

| Halaman | Konten terlihat | Menu/submenu/dialog/opsi dan nilai | Pintasan | Status Linux/relevansi |
|---:|---|---|---|---|
| 1 | Menu utama `Audio` dengan submenu `Select Audio Stream` terbuka | `Both`; `Left channel`; `Right channel`; `Both` terlihat dipilih | `A` pada `Select Audio Stream`; `Shift+E` Equalizer; `Shift+X` transform filter | Channel selection perlu dibedakan dari track audio; track sudah ada, Left/Right output belum |
| 2 | Submenu `Audio Renderer` | `Auto select (Recommended)`; `Default DirectSound Device`; `Default WaveOut Device`; `Built-in DirectSound Audio Renderer (Crossfade)`; `Built-in WASAPI Audio Renderer`; `Null Audio Renderer (Compressed)`; `Null Audio Renderer (Uncompressed)` | — | Windows DirectSound/WaveOut/WASAPI tidak dipetakan langsung ke Linux |
| 3 | Submenu/halaman renderer | `Renderer: Default Audio Device (Recommended)` | — | Config functional path, bukan Windows API parity |
| 4 | Submenu `Audio Renderer (2nd Device)` | `Disable (Recommended)` | — | Second output belum ada |
| 5 | Submenu `Output Speakers` | `1/0/0 - 1.0 Mono`; `2/0/0 - 2.0 Stereo (Recommended)`; `3/0/0 - 3.0 Channels`; `4/0/1 - 4.0 Surround`; `2/0/2 - 4.0 Channels`; `3/0/2 - 5.0 Channels`; `5/0/2 - 7.0 Channels`; berbagai channel/Dolby/Surround/LFE; `Same as input` mungkin tersedia di bagian bawah | — | Sebagian dapat dipetakan melalui GStreamer/PipeWire/mpv; belum ada UI channel map |
| 6 | Submenu `Output Format/Resample` | `16-bit (Recommended)`; format 8/16/24/32/floating menurut dropdown | — | mpv/GStreamer/VLC memilih format melalui backend; tidak ada format control UI |
| 7 | Submenu `Output Mode` | `PCM (Default)`; `LPCM`; `Pass-through after AC3 re-encoding`; `Pass-through after DTS re-encoding`; item pass-through kondisional | — | Pass-through/exact Windows output tidak bisa dipastikan Linux; source recording terpisah |
| 8 | Submenu `Playback Volume` | `Default volume control (Recommended)`; kemungkinan `Volume control settings...` | — | Kontrol volume aplikasi sudah ada; advanced per-channel belum |
| 9 | Submenu `Playback Volume` terbuka | `Volume control settings...` | — | Harus membuka dialog halaman 10–13 |
| 10 | Dialog `Advanced Volume Control` | `Method: Default volume control (Recommended)`; `Volume step: 5`; `Max amplification: 100`; `Startup volume: 100`; checkbox adjust wave volume; accelerate control; individual control; pre-amplify | — | Sebagian volume step/amp sudah ada, batas dan metode belum terstandarkan |
| 11 | Dialog lanjutan, tab/state metode volume | `Method: Default volume control`; volume step dan startup control terlihat; beberapa checkbox belum dipilih | — | Gambar tidak membuktikan default; periksa sebagai state hanya |
| 12 | Dialog lanjutan | Individual volume control; prevent clipping; normalisasi/replaygain dan per-channel controls tampak di bagian bawah | — | Clipping/preamp/LFE belum ada |
| 13 | Dialog volume per-channel lengkap | Master, Left, Right, Center, BackLeft, BackRight, SideLeft, SideRight, LFE masing-masing 100%; pre-amplify AC3/DTS 5.0 dB; ReplayGain choices; Prevent clipping terlihat | — | Per-channel balance belum lengkap; system volume hanya sink Linux |
| 14 | Menu action/shortcut | `Increase Master Volume`: `Ctrl+Alt+Shift+Up`; halaman juga menangkap submenu volume | `Ctrl+Alt+Shift+Up` | Implemented on Linux: remappable system-volume increase, 5% per press, capped at 100%; requires the existing `pactl`/PulseAudio-compatible system service |
| 15 | `Equalizer Presets` terbuka | `(Default)`, Classical, Club, Dance, Full Bass, Full Bass & Treble, Full Treble, Laptop, Large Hall, Live, Loudness, Party, Pop, Reggae, Rock, Ska, Soft, Soft Rock, Techno | — | Semua nama dan 10 band ada; kurva angka PotPlayer tidak terbaca |
| 16 | `Audio Sync` submenu | `Default Audio Sync` | — | Menu/path belum terimplementasi |
| 17 | `Audio Sync` > `Adjust Audio Sync...` | Pembuka dialog sync | — | Perlu implementasi delay backend |
| 18 | Dialog `Adjust Sync` | `Sync value (ms): 0` state; Apply/OK/Cancel | — | Belum ada offset audio; gunakan mpv/GStreamer/VLC yang dapat diuji |
| 19 | Area audio effects | Submenu terlihat; child pilihan tidak terbaca penuh pada screenshot | — | Belum ada efek audio terstruktur |
| 20 | Pilihan `Language/Sync/Other Settings...` atau setting audio bahasa/sync | Pembuka dialog pengaturan audio | — | Sejajar dengan dialog halaman 21–23 |
| 21 | Dialog `Language/Sync/Other` | Selection method Prefer specified languages (Recommended); preferred languages; turn off subtitles with `*`; preferred stream 1; keep audio sync changes; audio sync step 50 ms; default audio sync 0 ms; 2nd-device sync 0 ms; Voice Removal/Emphasis; Swap Stereo Channels | — | Sebagian bahasa track sudah ada; sync/voice removal/channel swap belum |
| 22 | State dialog yang sama | Nilai audio sync step 50/5 dan 0 ms terlihat; Voice Removal/Emphasis/Swap terlihat | — | State bukan default |
| 23 | State dialog yang sama | Variasi pilihan preferred language/stream dan sinkronisasi; semua checkbox tetap harus diverifikasi | — | Tidak boleh menyimpulkan default dari highlight |
| 24 | `Audio Recording` submenu | `Record Audio...` dan shortcut `Shift+Alt+R` terlihat | `Shift+Alt+R` | Ada rekaman audio source via FFmpeg untuk Video recording; UI Audio-specific belum lengkap |
| 25 | Dialog `Audio Recorder` | Storage path; Format OGG; 128 kbps; filename; sample rate; channels; recording size; elapsed time; Auto record on play start; Start/Open Storage Folder/Close | — | OGG format/bitrate dan rekaman terpisah belum tersedia sebagai audio menu |
| 26 | Dialog Audio Recorder, state format lain | Storage path dan `Format: OGG` terlihat; kontrol sampling/bitrate | — | State screenshot |
| 27 | Dialog Audio Recorder lanjutan | Format OGG; bitrate options 128 kbps | — | Wajar digabungkan dengan p.25–26 |
| 28 | Submenu `Open Audio Storage Folder` | Pembuka folder tempat capture disimpan | — | Ekspor lokal capture perlu folder rekaman tersendiri |
| 29 | Dialog pemilihan folder | Folder tujuan capture audio dan tombol `Select Folder` | — | Belum ada konfigurasi storage audio |
| 30 | Submenu `Audio Pitch` | `Default Audio Pitch`; `Shift+K` terlihat | `Shift+K` default audio pitch | Waktu/pitch ratio sudah ada melalui playback speed, pitch-only belum |
| 31 | Submenu pitch lanjutan | `Decrease Audio Pitch`, `Increase Audio Pitch`, pilihan default | `Shift+H`, `Shift+J` terlihat pada beberapa OCR; perlu verifikasi visual | Belum ada kontrol pitch independen |
| 32 | `Audio Processing Settings...` terbuka | Pembuka dialog Audio Processing Settings | — | Pembuka belum ada; Control Panel Audio adalah pengganti parsial |
| 33 | Dialog `Audio Processing Settings`, state utama | Audio Renderer Auto (Recommended); pass-through device; 2nd device Do not use; 2.0 Stereo; 16-bit; same input; normal quality; resample always/48000; PCM 640 kbps; mixer 100; expand stereo; LFE; headphone/Dolby buttons | — | Sebagian EQ/output; mix, resample, pass-through, codec format belum |
| 34 | State dialog output | Auto; Default output device; Crossfade renderer; PCM 640 kbps; sama dengan state p.33 | — | Screenshot state |
| 35 | State dialog output lanjutan | Null/Compressed/Uncompressed renderer; PCM 640 kbps | — | Tidak dapat dipetakan satu-ke-satu |
| 36 | Dialog dengan section `Audio Output` dan mixer | Default output device; renderer; speaker config; sample rate; resampler; output format; Expand stereo; Mixer Level; LFE | — | Backend APIs terbatas |
| 37 | Dropdown speaker config terbuka | 1.0 Mono; 2.0 Stereo (Recommended); 3.0; 4.0; 5.0; 6.0; 7.0; 1.1 hingga 7.1/LFE; Dolby Pro Logic/Surround, Virtual headphone/surround/Dolby decoder | — | Jangan mengklaim exact Windows/HRTF/Dolby |
| 38 | Dialog/output format/resample | 16-bit, 32-bit floating point, sample rate same-as-input; resampler options | — | mpv ffmpeg/GStreamer bisa, UI output format belum |
| 39 | Dropdown sample-rate | 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025 Hz dan mungkin lebih | — | ffmpeg/GStreamer resampling teknis mungkin |
| 40 | Dropdown output format | PCM, LPCM | — | PCM/LPCM pass-through berbeda di Linux |
| 41 | State dialog lengkap | Auto, default device, stereo, resampler normal quality, 48000 Hz, 640 kbps PCM, Dolby/headphone section | — | Konfigurasi Windows terspesifik |
| 42 | Dialog `Built-in Audio Decoder Configuration` | MP1/MP2/AAC/EAC3/TrueHD/MLP/DTS/DTS-HD/DVD LPCM/Blu-ray LPCM/Vorbis/FLAC dropdowns; prioritize FFmpeg float; pass-through; AC3/EAC3/TrueHD/DTS/MLP/DTS-HD; compatible connection/48000 Hz | — | mpv FFmpeg/libavdec internal, tanpa pilihan DLL Windows |
| 43 | Decoder config lanjutan | MP1–FLAC choices dan pass-through; state FFmpeg choices | — | Per-codec Windows component tidak bisa exact |
| 44 | Decoder config lanjutan | Built-in MPA decoder, FFmpeg, prioritization float, pass-through TrueHD/MLP/DTS choices | — | Linux mapping via ffmpeg |
| 45 | MP1 dropdown terbuka | Built-in FFmpeg Decoder (Recommended); choices decoder | — | Bukti pilihan decoder screenshot |
| 46 | MP1 dropdown/state FFmpeg | FFmpeg6.dll / built-in FFmpeg; pass-through; TrueHD/DTS options | — | Windows DLL names harus diabaikan |
| 47 | Decoder config state | Variasi dropdown MP1–DTS | — | Tidak ada implementasi generic DLL |
| 48 | Decoder config state | System MFT/DMO dan FFmpeg choices | — | Tidak bisa Linux karena MFT/DMO Windows |
| 49 | Decoder config state | System MFT / FFmpeg dan pass-through | — | Tidak bisa Linux exact |
| 50 | Decoder config state | FFmpeg minimum/FFmpeg6 choices | — | Windows DLL internals |
| 51 | Decoder config state | DTS dan DTS-HD dropdown; compatible connection | — | Codec stack managed Linux |
| 52 | Decoder config state | DTS/DTS-HD pass-through; FFmpeg minimum options | — | Tidak ada UI decoder per codec |
| 53 | Decoder config state | MP1–DVD LPCM + pass-through | — | Native ffmpeg/mpv |
| 54 | DVD LPCM dropdown | Default Decoder (Recommended); compatible connection | — | MPV/LAV no exact selector |
| 55 | Blu-ray LPCM state | Default Decoder (Recommended) | — | Linux disc support bukan sama |
| 56 | Vorbis/FLAC state | Default/FFmpeg choices; checkboxes | — | ffmpeg/Libavdec |
| 57 | WMA1 dropdown | System DMO; Built-in FFmpeg Decoder; System MFT Decoder; FFmpeg64.dll | — | WMA decoding via ffmpeg, Windows MFT/DMO tidak dipetakan |
| 58 | WMA2 dropdown | DMO/MFT/FFmpeg pilihan | — | Functional codec support only |
| 59 | WMA Pro dropdown | DMO/MFT/FFmpeg | — | Functional codec support only |
| 60 | WMA Lossless/Voice dropdown states | System DMO/MFT/FFmpeg choices | — | Functional codec support only |
| 61 | Various decoder dropdown state | System DMO/DMC/MFT, FFmpeg, built-in | — | Tidak ada exact Windows component UI |
| 62 | Alternative decoder rows | DMO/DMC/MFT/FFmpeg choices; pass-through muxer mulai terlihat | — | Windows APIs tidak dapat diterapkan |
| 63 | Pass-through muxer dropdown | Default Pass-through Muxer; Alternative Pass-through Muxer; FFmpeg pass-through muxer | — | ALSA/PipeWire pass-through tidak sama |
| 64 | Muxer dropdown lanjutan | pilihan muxer dan codec pass-through | — | mpv/ffmpeg/Linux muxers only |
| 65 | DTS/MPA muxer state | Default Pass-through Muxer; Alternative Pass-through Muxer; FFmpeg pass-through | — | Not exact Windows |
| 66 | DTS/MPA muxer state dengan dropdown | Alternative and FFmpeg pass-through muxer options | — | Not exact Windows |
| 67 | Decoder/muxer state akhir | Various pass-through muxers, DMO/DMC/MFT/FFmpeg choices | — | Reserved for Windows API residual; Linux uses backend-owned codec stack |

## Implementation evidence already found

- Embedded audio tracks and external audio: `AudioTrackController` selects
  `media_kit` audio tracks and loads a local external audio file only for mpv.
- 10-band equalizer: persisted/usable in mpv, GStreamer, and VLC; mpv uses
  FFmpeg `equalizer`, GStreamer uses `equalizer-nbands`, VLC uses libVLC bands.
- Output device: mpv audio device API; native GStreamer/VLC method routing.
- System volume: PulseAudio-compatible `pactl` controls average sink volume
  while scaling relative channel levels.
- Existing player volume/mute and playback rate/three pitch modes exist in
  separate controllers.

## Audio.pdf implementation status

- Added mpv/Linux Audio Processing controls in the Control Panel: Both/Left/
  Right/Swap channels, audio delay in milliseconds, left/right balance,
  mono/stereo/quad/5.1/7.1 output layout, 32/44.1/48/96 kHz sample-rate
  options, voice removal/emphasis, and independent 50–200% pitch. GStreamer
  and VLC display these controls as unavailable rather than applying unknown
  or untested graphs.
- Added persisted settings with default 0 ms sync, 100% left/right balance,
  same-as-input layout/rate, pitch 100%, and both-channel output. Invalid
  persisted values are bounded or reset to defaults.
- Added a direct **Start/Stop audio-only recording** action to the Audio menu.
  It reuses the existing FFmpeg/source-recording implementation and writes
  `.mka`; it does not add a separate Windows-style recorder.
- Added remappable **Increase system volume** (`Ctrl+Alt+Shift+Up` by default).
  It raises the default Linux sink by 5 percentage points, preserves relative
  channel levels, and never lowers a sink already at or above 100%.
- No new apt dependency was added. Existing `libmpv2`, `ffmpeg`,
  `pulseaudio-utils`, GStreamer, and VLC packages remain sufficient.
- DirectSound/WASAPI/WaveOut, ASIO-like second-device behavior, DMO/MFT DLL
  selectors, Windows pass-through muxers, and exact Windows transform-filter
  parity remain unsupported. They are documented as unavailable in Linux,
  not silently emulated.

## Dependencies and apt scope

No new application dependency was introduced by this PDF inventory. The existing
Debian control already includes `pulseaudio-utils`, `ffmpeg`, `libmpv2`,
GStreamer audio plugins, and VLC libraries. No new apt package is justified
yet: pass-through, channel mapping, per-channel volume, and per-codec decoder
selection require feature/API design and runtime evidence first.

## Manual Debian/Ubuntu validation

1. Start mpv playback and open Control Panel > Audio. Verify Both, Left,
   Right, and Swap alter a known stereo test file. Reset and confirm the original
   left/right mix returns.
2. Set sync to a visible positive/negative value and verify subtitle/audio
   offset behavior against an aligned test clip; reset to 0 ms.
3. Set left/right balance to 50/150, mono/stereo/5.1/7.1 layout, and each
   supported sample rate. Check that the graph is applied only with mpv and
   that GStreamer/VLC report the mpv-only limitation.
4. Enable voice removal and voice emphasis separately, then together; verify
   the filter graph does not affect existing equalizer or playback-rate choices.
5. Set pitch to 50%, 100%, and 200%, restart playback, and verify persisted
   values restore. A pitch graph requiring unavailable `rubberband` support
   must produce an explicit filter error.
6. Start and stop audio-only recording from the Audio menu. Confirm `.mka`
   output, first audio stream selection, no video subtitle data, and hourly
   segment behavior already provided by the FFmpeg recorder.
7. On Linux, press `Ctrl+Alt+Shift+Up` and verify the default sink rises by 5
   percentage points without changing relative channel balance; verify it
   stops increasing at 100%. Remap the key and confirm plain Up continues to
   control player volume. With `pactl` unavailable, verify an actionable
   warning is shown.
