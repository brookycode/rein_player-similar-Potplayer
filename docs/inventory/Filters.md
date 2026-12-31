# PotPlayer Filters inventory

## Sources and scope

- Source: [`PotPlayer/Filters.pdf`](../../PotPlayer/Filters.pdf)
- Pages: 145
- Method: rendered at 100 dpi and OCR-checked against screenshots; key
  dialog states were inspected directly. The screenshot PDF has no reliable
  text layer.
- A highlighted, checked or `Recommended` state is captured state, not a
  proven Rein Player or PotPlayer default.

## Per-page inventory

| Halaman | Konten/tab | Opsi/dialog/pilihan terlihat | Pintasan | Status Linux |
|---:|---|---|---|---|
| 1 | Menu `Filters` / start state | `Built-in DTV/TV Video Decoder`; `Manage filter` context | `Ctrl+F` | Rein Player has a Filters root menu with persisted custom mpv video/audio graphs and enable/disable actions; DTV/TV and the PotPlayer filter manager are Windows-specific |
| 2 | Menu/filter context state | Filter-related context list | — | No DirectShow equivalent |
| 3 | Filter menu state | Filter context remains open | — | No exact Windows menu mapping |
| 4 | `Filter Management > Built-in Transform Filter` | Built-in Video Transform Filter settings; Built-in Audio Transform Filter checked; stream switcher choices | — | Some Linux mpv/GStreamer alternatives exist, not the Windows built-in transform filter |
| 5 | Transform filter state | Video Transform disable condition file extension; audio transform recommended | — | Partial: existing app filters/Equalizer, no PotPlayer transform component |
| 6 | Transform filter state | Disable conditions for source, file extension, input size, missing subtitles, built-in video stream | — | Not a Linux runtime API; ignore Windows-only conditions |
| 7 | `Source/Splitter` priority | Normal/Damaged ASF, Matroska, MPEG, MPEG-2 TS, MP4/OGM/3GP, FLV, AVI/REAL, MKV | `Built-in ...` choices and `Recommended` | Linux demuxer stack owned by ffmpeg/mpv/GStreamer, no selectable DirectShow splitter |
| 8 | `Source/Splitter` priority | Normal/Damaged ASF, Matroska, MPEG-1/2/TS, MP4/OGM/3GP, FLV, Real | — | Backend-owned demuxing |
| 9 | `Source/Splitter` priority | MKV, MPEG-1/2/TS, MP4/OGM/3GP and Real choices | — | No exact Windows source/splitter list |
| 10 | `Source/Splitter` priority | ASF, Matroska, MPEG and AVI/FLV families | — | No exact Windows list |
| 11 | `Source/Splitter` priority | Built-in and FFmpeg splitter choices | — | mpv/ffmpeg and GStreamer demuxers are alternatives |
| 12 | `Source/Splitter` priority | ASF/MKV/MPEG/MP4/OGM/FLV/Real combinations | — | Backend-owned |
| 13 | `Source/Splitter` priority | Full container list with built-in choices | — | Backend-owned |
| 14 | `Source/Splitter` priority | Full container list with active dropdown state | — | Backend-owned |
| 15 | `Source/Splitter` priority | ASF, MKV, MPEG dropdown selections | — | Backend-owned |
| 16 | `Source/Splitter` priority | ASF/Damaged ASF/MKV/MPEG choices | — | Backend-owned |
| 17 | `Source/Splitter` priority | ASF/MKV/MPEG/MP4/OGM/Real priority rows | — | Backend-owned |
| 18 | `Source/Splitter` priority | Normal/Damaged ASF, MKV, MPEG, MP4/OGM/3GP, FLV, Real | — | Backend-owned |
| 19 | `Source/Splitter` priority | Same container matrix with different active choices | — | Backend-owned |
| 20 | Source/splitter/format area | M2TS/OGG/FLV/WavPack/TA/TAK/Wave/Source/Splitter entries | — | Native ffmpeg/GStreamer splitters |
| 21 | Source/splitter dropdown state | MP4/OGG/FLV/WavPack/TA/TAK/Wave choices | — | Native demuxing only |
| 22 | Source/splitter dropdown state | MP4/OGG/FLV/WavPack/TA/TAK/Wave choices | — | Native demuxing only |
| 23 | Source/splitter dropdown state | Variations of `Built-in ...` and `FFmpeg ...` splitter choices | — | FFmpeg names are Windows-only DLL states; Linux uses FFmpeg libraries |
| 24 | Source/splitter dropdown state | MP4/OGG/FLV/WavPack/TA/TAK/Wave and parser choices | — | Native demuxing only |
| 25 | Source/splitter dropdown state | Source/splitter dropdown open with alternate choices | — | Backend-owned |
| 26 | Source/splitter dropdown state | IPC, WavPack, TA, TTA, TAK, Wave | — | Native codec/demux support |
| 27 | Source/splitter dropdown state | Built-in IPC/WavPack/TA/TAK/Wave plus FFmpeg TAK | — | Linux FFmpeg alternative |
| 28 | Source/splitter dropdown state | IPC/WavPack/TA/TAK/Wave, FFmpeg/LI/Parser choices | — | Backend-owned |
| 29 | `Source/Splitter Configuration` | Image format; playback time; embedded font; ordered chapters; segment linking; Matroska TrueHD/AC3; network; subtitle pins; interleaving; parse TrueHD/TRU-HD/DVD data | — | Partially analogous to libavformat/mpv options, not exact PotPlayer UI |
| 30 | Source/splitter configuration state | Alternate checked configuration values for Matroska/network/subtitle/interleave options | — | Partial backend support; no exact app setting |
| 31 | Video decoder priority table | Built-in decoder rows and filter priority tab | — | mpv hardware/software decoding exists separately |
| 32 | Video decoder priority table | Built-in decoders and default selections | — | Linux ffmpeg/mpv decoder stack |
| 33 | Video decoder priority table | Active `Built-in ... (Recommended)` decoder rows | — | Backend-owned |
| 34 | Video decoder priority table | Default/Built-in decoder alternatives | — | Backend-owned |
| 35 | Video decoder priority table | Active decoder dropdown state | — | Backend-owned |
| 36 | Video decoder priority table | Built-in decoder rows | — | Backend-owned |
| 37 | Video decoder priority table | Built-in decoder rows | — | Backend-owned |
| 38 | Video decoder priority table | Built-in/default recommended decoder choices | — | Backend-owned |
| 39 | Video decoder priority table | Built-in and system-default choices | — | Linux uses ffmpeg/libavcodec |
| 40 | Video decoder priority table | Built-in and system-default choices | — | Linux uses ffmpeg/libavcodec |
| 41 | Video decoder priority table | Built-in/system-default choices | — | Linux uses ffmpeg/libavcodec |
| 42 | Video decoder priority table | Built-in/system-default choices | — | Linux uses ffmpeg/libavcodec |
| 43 | Video decoder priority table | Codec rows with Recommended states | — | Linux uses ffmpeg/libavcodec |
| 44 | Video decoder priority table | Built-in decoders plus image/VHS entries | — | Backend-owned |
| 45 | Video decoder priority table | Image and VHS decoder choices | — | Backend-owned |
| 46 | Video decoder priority table | Image and VHS decoder choices | — | Backend-owned |
| 47 | Video decoder priority table | Image and VHS decoder choices | — | Backend-owned |
| 48 | Video decoder priority table | Image/VHS/System default/Built-in choices | — | Backend-owned |
| 49 | Video decoder priority table | Decoder dropdown state | — | Backend-owned |
| 50 | Video decoder priority table | Decoder dropdown state | — | Backend-owned |
| 51 | Video decoder priority table | Final decoder-priority rows | — | Backend-owned |
| 52 | `Built-in Video Decoder Configuration` | General settings: output queue, reduce frame rate, TV/movie recognition, stream aspect ratio, closed captions, H.264 skip loop, decoder compatibility | — | mpv deinterlace/aspect/hwdec alternatives; no PotPlayer closed-caption internals |
| 53 | Video decoder configuration | Output queue, reduce frame rate, recognition, aspect ratio, closed captions | — | Partial: deinterlace/aspect/HW decoding |
| 54 | Video decoder configuration | Same general settings with active state | — | Partial |
| 55 | Video decoder configuration | `Use output queue`, frame-rate reduction, recognition, stream aspect, closed captions, H.264 skip-loop | — | Partial |
| 56 | Video decoder configuration | General/hardware settings | — | Partial |
| 57 | Video decoder configuration | H.264 loop filter settings visible | — | mpv/libavcodec exposes backend properties; no exact UI |
| 58 | Video decoder configuration | General/hardware settings with H.264 skip-loop | — | Partial |
| 59 | Video decoder configuration | General settings and active H.264 controls | — | Partial |
| 60 | Video decoder configuration | Output queue/frame-rate/recognition/aspect/closed-captions | — | Partial |
| 61 | Video decoder configuration | General settings state | — | Partial |
| 62 | Video decoder configuration | H.264 skip-loop state | — | Partial |
| 63 | Video decoder configuration | General settings state | — | Partial |
| 64 | Video decoder configuration | General settings state | — | Partial |
| 65 | Video decoder configuration | General settings + closed captions/H.264 controls | — | Partial |
| 66 | Video decoder configuration | H.264 skip-loop state | — | Partial |
| 67 | Video decoder configuration | H.264 skip-loop state | — | Partial |
| 68 | Video decoder configuration | H.264 skip-loop state | — | Partial |
| 69 | Video decoder configuration | H.264 skip-loop state | — | Partial |
| 70 | Video decoder configuration | H.264 skip-loop state | — | Partial |
| 71 | Video decoder configuration | H.264 skip-loop state | — | Partial |
| 72 | Video decoder configuration | General settings + `Prioritize D3D11/DXVA` | — | D3D11/DXVA is Windows-only; Vulkan/VAAPI/VDPAU via mpv alternative |
| 73 | Video decoder configuration | General settings state | — | Linux hardware decoder alternative |
| 74 | Video decoder configuration | `Use output queue`; frame reduction; `Prioritize D3D11 DXVA`; stream aspect; closed captions | — | DXVA/D3D11 unsupported; mpv auto-safe hardware decoding is the alternative |
| 75 | Video decoder configuration | D3D11/DXVA and general settings | — | Windows-only |
| 76 | Video decoder configuration | General settings + decoder dropdown | — | Partial |
| 77 | Video decoder configuration | D3D11/DXVA state | — | Windows-only |
| 78 | Video decoder configuration | General settings + built-in decoder choices | — | Partial |
| 79 | Video decoder configuration | General settings state | — | Partial |
| 80 | Video decoder configuration | D3D11/DXVA state | — | Windows-only |
| 81 | Video decoder configuration | D3D11/DXVA state | — | Windows-only |
| 82 | Video decoder configuration | D3D11/DXVA state | — | Windows-only |
| 83 | Video decoder configuration | D3D11/DXVA state | — | Windows-only |
| 84 | Video decoder configuration | General settings state | — | Partial |
| 85 | Video decoder configuration | D3D11/DXVA state | — | Windows-only |
| 86 | `Filter Management Information` | Warning: built-in codecs are adequate; external filters add instability/quality risk | — | Rein Player should keep backend-owned codec and filter choices |
| 87 | Information page | Recommended to avoid external filters; instability/quality/compatibility warning | — | Documentation/UX warning only |
| 88 | Information/history page | DirectShow filter counts and compatibility/blu-ray LPCM warnings | — | DirectShow has no Linux exact parity |
| 89 | Information page | External codecs may cause instability/quality loss | — | Documentation/UX warning |
| 90 | Information page | DMO/DirectShow components listed | — | Windows-only |
| 91 | DirectShow filter inventory | Source URL, file stream renderer, MPEG encoders/decoders, MP3/MP2 DMO, null renderer, overlay mixer | — | Windows-only DirectShow/DMO inventory |
| 92 | Audio decoder priority table | MP1/MP2/AAC/AC3/EAC3/TrueHD/MLP/DTS/DTS-HD/FLAC | — | mpv/ffmpeg codec stack |
| 93 | Audio decoder priority table | Same codec list with active default choices | — | mpv/ffmpeg codec stack |
| 94 | Audio decoder priority table | Same codec list with alternate active choices | — | mpv/ffmpeg codec stack |
| 95 | Audio decoder priority table | MP1/MP2/AAC LATM/EAC3/MLP/DTS/DTS-HD etc. | — | mpv/ffmpeg codec stack |
| 96 | Audio decoder priority table | MP1/AAC/TrueHD/MLP/DTS/DTS-HD/DVD LPCM/Blu-ray LPCM | — | mpv/ffmpeg codec stack |
| 97 | Audio decoder priority table | Audio decoder priority rows | — | Backend-owned |
| 98 | Audio decoder priority table | MP1/AAC/TrueHD/MLP/DTS and other choices | — | Backend-owned |
| 99 | Audio decoder priority table | Audio decoder priority rows with System Default/Built-in choices | — | Backend-owned |
| 100 | Audio decoder priority table | Audio decoder priority rows | — | Backend-owned |
| 101 | Audio decoder priority table | MP1/AAC/MP2/TrueHD/DTS rows | — | Backend-owned |
| 102 | Audio decoder priority table | MP1/AAC/MLP/DTS rows | — | Backend-owned |
| 103 | Audio decoder priority table | MP1/AAC/MP2/TrueHD/MLP/DTS rows | — | Backend-owned |
| 104 | Audio decoder priority table | MP1/AAC/MP2/TrueHD/DTS rows | — | Backend-owned |
| 105 | Audio decoder priority table | MP1/MP2/TrueHD/MLP/DTS/DTS-HD rows | — | Backend-owned |
| 106 | Audio decoder priority table | MP1/MP2/TrueHD/MLP/DTS/DTS-HD rows | — | Backend-owned |
| 107 | Audio decoder priority table | WMA1/WMA2 and FFmpeg/Built-in/System choices | — | WMA via ffmpeg; no WMA DMO/DLL selector |
| 108 | Audio decoder priority table | WMA VI/WMA 9 and decoder choices | — | ffmpeg alternative |
| 109 | Audio decoder priority table | WMA VI and MP1/MP2/Built-in choices | — | ffmpeg alternative |
| 110 | Audio decoder priority table | WMA VI dropdown/Built-in/System choices | — | ffmpeg alternative |
| 111 | Audio decoder priority table | WMA VI/COP/MP1/MP2 and pass-through references | — | ffmpeg alternative |
| 112 | Audio decoder priority table | WMA VI/MP1/MP2 and pass-through | — | ffmpeg alternative |
| 113 | Audio decoder priority/filter priority | MP1/MP2/TrueHD/DTS plus Filter Priority tab | — | Backend-owned |
| 114 | `Built-in Audio Decoder Configuration` | DVD LPCM, Blu-ray LPCM, FFmpeg settings, float decoder, pass-through, AC3/EAC3/TrueHD/DTS/DTS-HD | — | mpv/ffmpeg pass-through only via verified OS/HDMI hardware |
| 115 | Audio decoder configuration | FFmpeg DRC, prioritize float decoder, pass-through S/PDIF/HDMI, codec disable choices | — | ffmpeg/mpv alternative; hardware pass-through depends on PipeWire/ALSA |
| 116 | Audio decoder configuration | MPA decoder, MFT decoder, pass-through, TrueHD/DTS choices | — | MFT and Windows DMO unsupported |
| 117 | Audio decoder configuration | DVD/Blu-ray LPCM/FFmpeg settings and pass-through | — | ffmpeg/mpv alternative |
| 118 | Audio decoder configuration | FFmpeg, MFT, pass-through dropdown states | — | MFT unsupported; FFmpeg is alternative |
| 119 | Audio decoder configuration | FFmpeg/MFT/TrueHD/DTS-HD states | — | MFT unsupported |
| 120 | Audio decoder configuration | FFmpeg/MFT/TrueHD/DTS-HD states | — | MFT unsupported |
| 121 | Audio decoder configuration | MP1/MP2/TrueHD/MLP/DTS/DTS-HD/LPCM and FFmpeg settings | — | ffmpeg/mpv alternative |
| 122 | Audio decoder configuration | MP1/MP2/MLP/DTS/LPCM and FFmpeg settings | — | ffmpeg/mpv alternative |
| 123 | Audio decoder configuration | MP1/MP2/MLP/DTS/DVD/Blu-ray LPCM choices | — | ffmpeg/mpv alternative |
| 124 | Audio decoder configuration | MP1/MP2/MLP/DTS/LPCM choices | — | ffmpeg/mpv alternative |
| 125 | Audio decoder configuration | MP1/MP2/TrueHD/DTS/LPCM and FFmpeg settings | — | ffmpeg/mpv alternative |
| 126 | Audio decoder configuration | MP1/MP2/TrueHD/MLP/DTS/LPCM choices | — | ffmpeg/mpv alternative |
| 127 | Audio decoder configuration | Default decoder/pass-through states | — | ffmpeg/mpv alternative |
| 128 | Audio decoder configuration | MP1/MP2/TrueHD/LPCM/pass-through state | — | ffmpeg/mpv alternative |
| 129 | Audio decoder configuration | EAC3/DVD/Blu-ray/Vorbis/FLAC, pass-through, DRC | — | ffmpeg/mpv alternative |
| 130 | Audio decoder configuration | WMA/Vorbis/FLAC/DMO/FFmpeg dropdown states | — | DMO unsupported; ffmpeg alternative |
| 131 | Audio decoder configuration | EAC3/DVD/Blu-ray/Vorbis/FLAC and pass-through | — | ffmpeg/mpv alternative |
| 132 | Audio decoder configuration | DMO/MFT/FFmpeg/WMA/AC3 decoder choices | — | DMO/MFT unsupported |
| 133 | Audio decoder configuration | DMO decoder list and FFmpeg settings | — | DMO unsupported |
| 134 | Audio decoder configuration | DMO/FFmpeg and Windows codec combinations | — | DMO unsupported |
| 135 | Audio decoder configuration | FFmpeg settings, DRC, EAC3, DVD/Blu-ray LPCM, pass-through muxer, Vorbis/FLAC | — | ffmpeg/mpv alternative |
| 136 | Audio decoder/pass-through muxer | WMA/DMO/FFmpeg muxer choices | — | DMO unsupported |
| 137 | Audio decoder/pass-through muxer | FFmpeg settings, pass-through, LPCM, Vorbis/FLAC/TrueHD/DTS | — | ffmpeg/mpv alternative |
| 138 | Audio decoder/pass-through muxer | DMO/FFmpeg/Windows codec rows | — | DMO unsupported |
| 139 | Audio decoder/pass-through muxer | DMO/FFmpeg/Windows codec rows | — | DMO unsupported |
| 140 | `Filter Management Information` | Installed codecs, DMO/DMK, screen decoder, bluray LPCM, external-filter warning | — | Documentation/status only |
| 141 | `Add Filter`/filter inventory | File Source (URL), file stream renderer, file writer, flanger, chorus, time-scale, capturer, MIDI parser, MPEG decompressor, DMO | — | DirectShow/DMO unavailable; FFmpeg/libavfilter alternatives are possible |
| 142 | Filter archive/history | Filter history, language/menu/module/PxShader/DXVA/LPCM/filter information | — | Partial: existing shader menu and Linux hardware decoder; no Windows archive UI |
| 143 | Filter management information | Built-in codecs adequate; external-filter warning; no exact filter configuration | — | Rein Player keeps backend-owned codec/filter choices |
| 144 | `Add Filter`/DirectShow inventory | File source, URL, file stream renderer/writer, flanger, MIDI/MPEG decompressor/DMO | — | Windows DirectShow/DMO unavailable |
| 145 | Folder/browser state | PotPlayer user files/filter/browser content | — | No implementation requirement |

## Linux implementation status

- Rein Player now has a root `Filters` menu.
- It exposes separate persisted custom mpv video and audio filter strings.
- Each non-empty custom graph can be enabled or disabled from the Filters menu
  without deleting the saved graph. Enablement is persisted separately, and
  legacy custom graphs default to enabled to preserve their prior behavior.
- Empty strings clear their respective filter and preserve normal playback.
- Filter text is one line, limited to 4096 characters, and is either a direct
  `lavfi=[...]` graph or a simple graph wrapped automatically.
- GStreamer and VLC are explicitly unsupported for this custom mpv feature.
- No DirectShow, DMO, MFT, Windows DLL, D3D11/DXVA or WASAPI filter is loaded.
- Existing mpv hardware decoding, FFmpeg filters, GStreamer effects/shaders,
  audio EQ and VapourSynth remain separate from this menu.
- No new apt dependency was required.

## Manual Debian/Ubuntu validation

1. Switch to mpv and open `Filters > Custom mpv video filter`.
2. Apply `bwdif=mode=send_field` or a known benign filter to a test clip.
   Confirm existing playback is changed only as requested. Disable and
   re-enable the graph from the Filters menu; confirm the saved text remains
   available and the state persists after restarting. Clear removes the graph.
3. Apply an audio filter such as `aformat=sample_rates=48000`; disable and
   re-enable it without losing its graph text. Verify playback uses the new
   audio format. Clear it and restore input rate.
4. Use invalid filter syntax and confirm mpv/filter errors are visible rather
   than silently reported success.
5. Switch to GStreamer or VLC and confirm custom filter actions report that
   these controls require mpv.
6. Restart the application and verify saved filter strings apply only to mpv.
