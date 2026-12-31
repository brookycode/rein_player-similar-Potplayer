# PotPlayer `Video.pdf` inventory

## Source and scope

[`PotPlayer/Video.pdf`](../../PotPlayer/Video.pdf) contains 105 screenshot
pages. The PDF has no text layer, so labels and displayed values below were
read from the screenshots. A selected item, checked box, numeric value, or
Windows path records only that screenshot state; it is not assumed to be a
factory default.

## Video menu and keyboard shortcuts

The Video submenu is shown on pp. 1–6, 8, 22–26, 30, 36–37, 44, 55, 59–65,
68, 71, 73–75, 85, 87–88, 91–92, 95–96. No keyboard shortcut is shown for
opening the Video menu itself.

| Menu item / submenu | Visible actions and options | Shortcut shown |
|---|---|---|
| Video Renderer | Auto; VMR 7/9 Windowed or Renderless; EVR; EVR Custom Present; Haali; Madshi; MPC; built-in Direct3D 9, Direct3D 11 and OpenGL renderers; Null (compressed/uncompressed) | — |
| Pixel Shaders | Pre-Resize and Post-Resize shader lists; apply only to video image; reload list; open shader folder; display ICC, YCgCo, SMPTE ST 2084 and ST 2086 corrections; Pixel Shader Settings | Menu accelerator `S`; `Shift+P` (pre-resize), `Ctrl+Alt+P` (post-resize) |
| 3D Video Mode | Enable/disable/auto; source SBS, TAB or original image; output modes; swap/flip eyes; auto-detect input; right/bottom image positioning; stereo subtitle mode; settings | Menu accelerator `J` is visible; no action chord shown |
| Video Transform Filter | Cycle transform-filter usage; Always Use, Disable with conditions, Disable | `Ctrl+X` |
| Resize | Do nothing; resize for smaller/larger input; always resize; Video Resizing Settings | — |
| Deinterlacing | Cycle mode; Auto, Enabled, Disabled; Deinterlacing Settings | `Ctrl+I` |
| Extend/Crop | Aspect-ratio extending/cropping presets, pixel extension/crop, reset/move video position, Extend/Crop Video dialog | `Ctrl+Q` opens the dialog |
| Bottom Margin | No margin; 5%, 10%, 15%, 20%, 25%, 30% of video area; subtitle-only and Pan&Scan fallback toggles | `Ctrl+Alt+B` |
| Video Effects | Flip vertical/horizontal; rotate; soften; sharpen; auto/ordinary level; deblock; 3D and gradual/temporal denoise; luma/chroma offset; WarpSharp; deband; frame doubler; Effects settings | `Ctrl+P`, `Ctrl+Z`, `Ctrl+B`, `Ctrl+R`, `Ctrl+L`, `Ctrl+H`, `Ctrl+N`, `Ctrl+M` respectively for the visible actions |
| Screen Rotation | Do nothing; rotate 90/180/270 degrees; automatically rotate based on aspect ratio | `Alt+K` |
| Video Capture | Thumbnail; consecutive images; image storage folder; copy/save source frame or screen frame; BMP/JPEG/PNG/WEBP; filename/time/subtitle/aspect options | Menu accelerator `K`; `Alt+N`, `Ctrl+G`, `Ctrl+C`, `Ctrl+E`, `Ctrl+Alt+C`, `Ctrl+Alt+E` |
| Video Recording | Record; start/stop; set/open storage folder; store recordings in media folders | `Alt+C` |
| AviSynth / VapourSynth | Enable processing; preset folder; settings; choose an installed preset or script | No shortcut shown |
| 360° Video Mode | Disable/always/auto; Auto select, Equirectangular, Dual Fisheye, Cubemap, Equi-Angular Cubemap; camera-angle layout; 180° handling | — |
| Color controls | Disable/last used; brightness, contrast, saturation and hue +/- 1% | `Q`; `W`/`E`; `R`/`T`; `Y`/`U`; `I`/`O` |
| Video Processing Settings | Opens Video Output Settings | — |

The screen-rotation chord `Alt+K` and the Video submenu's letter accelerators
are recorded as displayed; the screenshots do not define a separate
configurable shortcut dialog for these actions.

## Dialogs, options, and visible values

| PDF page(s) | Screen / contents | Visible choices or values |
|---|---|---|
| 2 | Video Renderer menu | Renderer list is above; renderer names are Windows-specific in the reference. |
| 3–21 | Pixel Shader menus, Pixel Shader Settings, Shader Stacker, and shader folder | Pre-/post-resize stacks have enable/reorder/test controls. Included shader examples: sharpen, denoise, deinterlace, levels, grayscale, flip, invert, letterbox, and chroma upsampling. Color settings show SDR monitor luminance `125 nits`, Auto tone mapping, and HDR10+ dynamic tone mapping. These are screenshot states, not defaults. |
| 22–26, 30–35 | 3D Video Mode menu and settings | Input examples are SBS, TAB and Original Image. The dialog offers Individual SBS and synthesized TAB/SBS at full or half resolution, disable/enable/auto mode, X/Y offsets (`0`), full resolution, swap left/right, 3D-to-2D, row/column interleave, anaglyph variants, shutter-glasses/NVIDIA modes, and filename-based detection. Screenshot states vary. |
| 27–29 | Fade/3D/Location (subtitle settings) | Optional fade in/out; stereo subtitle mode, width/height depth, scale-before/after-output, override depth, infer mode from filename, and custom prioritized subtitle folders. A folder picker is shown. Fade values `20%` and `10%` appear in one state. Detailed subtitle behavior remains in the Subtitles inventory. |
| 36 | Transform-filter submenu | Cycle usage (`Ctrl+X`), Always Use (Recommended), Disable with conditions, Disable. |
| 37–43 | Video Resize Settings | Resize condition: Never, smaller-than-target, larger-than-target, Always. Methods: Fast Bilinear (Recommended), Bilinear, Bicubic, Gauss, Lanczos, Spline. Aspect handling: none, add margins, crop, combine margins and crop. Interlaced mode: Disabled (Recommended), Auto, Enabled. The dialog also shows match-size `300 × 200`, multiplier `2×`, explicit size `640 × 480`, and auto vertical-size calculation. Values shown are not confirmed defaults. |
| 44–54 | Deinterlacing Settings | Auto/Enabled/Disabled; top/bottom/auto field order; swap fields Never, swap image fields, swap interlace flag, or both; software/hardware deinterlacing; software methods include blending, linear interpolation/blend, cubic, median, lowpass, motion-adaptive, BOB, edge-line average and field resize; hardware choices include Auto/force weave/force bob/disabled. The dialog displays Auto and recommended values in its captured state. |
| 55–59 | Extend/Crop and Bottom Margin | Extend or crop by common aspect ratios (4:3, 16:9, 16:10, 1.85:1, 2.35:1), custom pixel/aspect ratio, reset and position movement. Dialog fields show pixel `0 × 0`, ratio `4:3`, horizontal/vertical position `50%`, and No Margin. Bottom margin supports No Margin and 5–30% steps. |
| 60–62 | Video Effects and Effects dialog | Flip, rotate, soften, sharpen, level, deblock, denoise, luma/chroma offset, WarpSharp, deband, frame doubler. The settings dialog exposes separate effect toggles and sliders; shown values include soften radius `3`, luma/chroma `100/150`, sharpen `200/200`, deblock `256`, gradual denoise `40`, 3D denoise `400/300/600`, temporal noise `100/700/1500`, WarpSharp `16/64`, and deband `1.5/16`. The screenshot shows sharpen and multi-threading selected; these are not confirmed defaults. |
| 63 | Screen Rotation submenu | Do nothing; 90°, 180°, 270°; auto 0°/90° or 180°/270° based on aspect ratio. |
| 64–73 | Video Capture menu, Thumbnail Image Creator, and Consecutive Image Capturer | Capture source frame or current screen; copy/save/as; BMP/JPEG/PNG/WEBP; include date/time, elapsed time, messages/subtitles; preserve aspect ratio; delete last frame. Thumbnail settings show JPEG quality `100`, width `1024`, Auto aspect, columns/rows/margins, file/time info, font and PotPlayer icon options. Consecutive capture shows JPEG, Original or custom `640 × 480`, quality `100`, `10` frames, interval-by-ms/frame options, and storage/name fields. |
| 74–86 | Video Recording menu, recorder, file-format/codec/size/FPS/audio/channel choices, and storage picker | MKV (Recommended), split every `60` minutes or `500 MB`, MPEG-4 video at `2000 kbps`, original size/FPS, MP3 at `128 kbps`, original sample rate, buffering, and channel choices through 5.1 are shown. The menu exposes Record (`Alt+C`), start/stop, set/open folder, and store into play folders. This is a captured configuration, not an asserted default. |
| 87–90 | AviSynth menu and settings | Enable processing; open preset folder; settings; installed presets/scripts. The dialog describes progressive-only processing and YV12 output, and shows delay `1000 ms`, buffer `10`, reset-on-seek and fast-output options. |
| 91–94 | VapourSynth menu and settings | Enable processing; preset folder; settings; installed scripts. The dialog describes progressive-only processing/YV12 output and shows fast-output and delay `1000 ms`. |
| 95 | 360° Video Mode submenu | Disable, Always Enable, Auto Enable, format selection, 4×90° camera views, limit to 180°, treat 180° as 360°. |
| 97–104 | Video Processing Settings > Video Output Settings | Windows output controls include renderer, VMR surface, Direct3D device/presentation, buffers, resizer, surface format/10-bit, exclusive fullscreen, background, cursor/display restrictions, VMR mixing, vsync, color range, D3D11 Super Resolution/RTX Video HDR, hardware HDR, subtitle depth, and Overlay Mixer options. The screenshots display combinations of Auto/Recommended values. These Direct3D/VMR/EVR controls do not establish Linux defaults or a Linux API equivalent. |
| 1, 96, 105 | Main Video menu / return state | Page 1 shows the Video submenu and color shortcuts; p. 96 returns to the player/menu. Page 105 contains no additional legible settings. |

## Linux `.deb` interpretation

- The PDF's brightness, contrast, saturation and hue controls overlap the
  existing Video Control Panel. Keep that implementation and its zero-valued
  persisted settings; do not add a second set of sliders. GStreamer additionally
  exposes persisted gamma and Gaussian blur/sharpen presets; mpv has explicit
  HDR-to-SDR tone mapping and software filter presets for grayscale, invert,
  sharpen, denoise, deblock, deband, soften, and smoothed auto levels. The
  mpv presets now compose in an ordered, persisted Video Effects stack; the
  legacy single-effect setting migrates to a one-item stack. CAS
  (Contrast Adaptive Sharpen) is available as a separately labeled
  edge-aware sharpening alternative, not a WarpSharp implementation. Frame
  doubling uses FFmpeg `minterpolate` at twice mpv's reported container FPS,
  only for a valid source rate up to 60 fps; it is opt-in and variable-frame
  rate results are approximate. These software effects use built-in
  libavfilter and require mpv. Exact WarpSharp, adjustable PotPlayer effect
  parameters, and all specialized denoise variants are still absent.
  GStreamer also has opt-in built-in GLSL grayscale/invert shaders and can
  load, persist, order, and reload a stack of up to 16 user-selected
  `.glsl`/`.frag` fragments (256 KiB each, 4 MiB total). The pre-resize stack
  runs before display scaling; a separate post-resize stack runs after the
  resize caps filter and is empty by default. On mpv,
  optional HDR auto-detection uses reported `pq`/`hlg` transfer or a signal
  peak above 1.0 to enable the existing CPU tone-mapping filter. It is
  disabled by default and depends on source metadata. Video > Color Adjustments
  can load and clear a manually selected `.icc`/`.icm` display profile through
  mpv's `icc-profile` option; the default is no selected profile. The profile
  path persists across launches. Automatic display-profile detection and
  YCgCo conversion remain unavailable; ICC rendering depends on an mpv renderer
  built with Little CMS. Visual validation with a known profile remains
  required.
- The PDF's current-screen-frame capture and the desktop screen-capture
  workflow in `Tools.pdf` are different operations. Rein Player has desktop
  screenshot capture via the Linux desktop portal, configured screen regions,
  and PIP composition. Tools > Capture Video Frame now saves the latest
  decoded video frame through mpv's screenshot API or the GStreamer/VLC
  playback texture. Tools also provides a configurable frame sequence
  (1–30 images, default 5; 100–5000 ms interval, default 700 ms, or paused
  mpv-only frame-step interval of 1–300 frames, default 30), a custom filename
  template with `{date}`, `{time}`, `{media}`, and `{index}` tokens, a
  six-sample thumbnail contact sheet with output width (default 1472), columns
  (default 3), margin (default 8), timestamp visibility, optional media
  filename, label font size (8–32 px, default 14), bold labels, and an optional
  generic Rein Player mark. New overlays default off to preserve the previous
  sheet output; the mark is not PotPlayer's logo. Custom font family/color and
  further metadata overlays remain absent. It also provides a
  selectable PNG/JPEG/BMP/WebP output format
  (default PNG; JPEG quality 100; WebP uses the packaged FFmpeg), copying the
  current video frame to the Linux image clipboard, and Matroska recording.
  Clipboard support uses GTK/GDK and can paste into compatible desktop
  applications; it is separate from the desktop screenshot portal. mpv uses
  `stream-record` by default; choosing a non-default codec or hourly split
  switches mpv to FFmpeg source recording. GStreamer/VLC also use FFmpeg to
  record audio/video from the source at the current position. FFmpeg source
  recording does not include player filters, subtitles, or overlays and rejects
  device/disc inputs. Additional thumbnail metadata fields and custom font
  family/color remain absent. The FFmpeg segment muxer offers time/frame split
  points, not a byte-size boundary. A synthetic HLS run using a 30,000-byte
  `hls_segment_size` target and two-second segments produced files of 517,564
  to 576,220 bytes, so that option is not a hard size cap.
  Tools can optionally record source audio only through FFmpeg as Matroska
  Audio (`.mka`) on any
  backend; on mpv this uses the FFmpeg source path instead of `stream-record`.
  It copies the first audio stream and excludes video, effects, subtitles, and
  overlays. Hourly splitting is available for this mode, but file-size splits
  are not. Audio uses source stream-copy (no re-encoding); no additional apt
  dependency is needed because the `.deb` already depends on `ffmpeg`.
  For GStreamer/VLC, Tools > FFmpeg recording video codec offers stream-copy
  (default), MPEG-4 Part 2 at 2000 kb/s, and H.264 via libx264 at CRF 23; audio
  remains copied. GStreamer/VLC can optionally split hourly to numbered MKV
  files; stream-copy splits on source keyframes, so a boundary may be later
  than 60 minutes. mpv exposes the same codec and hourly split choices, while
  retaining `stream-record` when stream-copy and split-off defaults are
  selected. The audio-only opt-in uses FFmpeg on all backends and exposes the
  hourly split setting. The chosen FFmpeg build must provide the selected
  encoder; failures are reported rather than silently falling back.
- Video > Geometry provides a custom pixel crop dialog on mpv and GStreamer.
  Left/right/top/bottom each accept whole numbers from 0 to 4096, persist
  across launches, and default to 0; oversized combined crops are clamped to
  preserve at least a 2-pixel frame when the source dimensions permit it.
  The Bottom Margin submenu adds No Margin and 5–30% steps in 5% increments,
  defaulting to 0%; the selected percentage crops the bottom of the active
  image area on mpv and GStreamer and persists across launches. It composes
  with pixel crop margins and selected GStreamer stereo-eye extraction.
  mpv also offers **Subtitle only (no video crop)**; when enabled, the chosen
  percentage adds padding to mpv subtitles and live transcription captions
  without cropping video. GStreamer and VLC keep the video-crop behavior and
  do not offer subtitle-only mode.
  `Ctrl+Alt+B` cycles through the available percentages; it does not open a
  separate dialog.
  Remappable `Ctrl+I` toggles the existing persisted deinterlace setting on
  mpv and GStreamer. It does not expose PotPlayer's Auto mode, field-order
  controls, or software/hardware method choices.
  Video > Geometry > Pan & Scan (mpv only) persists viewport zoom and
  horizontal/vertical pan; it leaves source dimensions unchanged and does not
  independently position stereo eyes or decode MVC. VLC does not expose the
  geometry controls.
  PotPlayer's screenshot shows zero pixel offsets in its Extend/Crop dialog
  (pp. 55–59); it does not show a shortcut for the Rein Player dialog.
- Video > Texture Scaling Quality selects Flutter interpolation (Backend
  default, Nearest-neighbor, Low, Medium, High). Backend default preserves the
  existing mpv `FilterQuality.low` and native texture `FilterQuality.medium`.
  This changes presentation interpolation only, not decoded frame size, and
  does not affect direct GStreamer GL/Vulkan overlay output. It is a Linux UI
  alternative, not a match for the PDF's decoder resize algorithms.
- Video > Video resize (mpv only) now offers Do not resize, resize only when
  the source is smaller than the target, resize only when it is larger, and
  always resize. The editable target defaults to `1280 × 720` and accepts
  dimensions from 16 to 8192; the resize method is Backend default unless
  the user chooses Fast Bilinear, Bilinear, Bicubic, Gauss, Lanczos, or Spline.
  mpv applies FFmpeg's `scale` filter after decode, preserves the source aspect
  ratio inside the target box, and makes output dimensions divisible by two.
  The smaller-than-target condition activates only when both source dimensions
  are below the target; the larger-than-target condition limits either
  dimension that exceeds it. This is software post-decode resizing, not a
  decoder/hardware target-size control. GStreamer and VLC do not expose this
  menu.
  It reuses existing `.deb` runtime packages `libmpv2` and `ffmpeg`; the
  Linux build host uses the existing build-only `libmpv-dev` package. No new
  apt dependency is introduced.
- GStreamer and VLC expose the same resize condition and target-size controls
  for their native output path. GStreamer inserts `videoscale` and a caps
  filter after geometry/deinterlacing; it sizes the output inside the target
  while preserving the input display aspect ratio. VLC chooses a fitted output
  buffer size in its existing video-format callback and uses libVLC's reported
  aspect ratio when available. These are decoded-output sizing controls, not
  decoder or hardware target-size controls. The resizer algorithm menu remains
  mpv-only. GStreamer applies changes during playback; VLC applies them when
  the next media is opened because its output callback dimensions are selected
  during format setup.
- The selected playback backend is mpv, GStreamer, or VLC. Backend selection
  is not the same as PotPlayer's renderer selection. Linux does not have exact
  VMR/EVR/Direct3D equivalents: VapourSynth, GStreamer elements, or FFmpeg
  filtergraphs can provide processing; mpv GPU output or GStreamer sinks such
  as `glimagesink` and `vulkansink` provide possible presentation paths; and
  OpenGL/Vulkan are graphics APIs. The current native GStreamer backend uses
  `appsink` and a Flutter texture by default; the Video menu now offers
  `glimagesink` and `vulkansink` as native-overlay alternatives in the same
  player viewport. They require visual validation with overlays and controls
  on X11 and Wayland.
- On Linux, **Video > Hardware decoding (mpv; restart required)** persists an
  opt-in `hwdec=auto-safe` choice for mpv. Off remains the default; the normal
  software-decoding path is unchanged, and mpv can fall back to software if a
  compatible decoder is unavailable. GPU drivers and codec support are
  system-specific, so no additional runtime apt package is declared.
- GStreamer currently supports rotation/flip, aspect crop, deinterlacing,
  user-configurable left/right/top/bottom pixel crop margins (0–4096, default
  zero; shared geometry dialog with mpv), gamma, Gaussian blur/sharpen, opt-in
  GLSL grayscale/invert, and an ordered stack of user-selected fragment
  shaders, plus explicit SBS/TAB single-eye extraction to a 2D view. mpv uses
  FFmpeg/libavfilter for rotation/flip, aspect crop, BWDIF deinterlacing,
  software effects, and stereo output. Both crop menus now include 16:10,
  1.85:1, and 2.35:1 alongside the existing presets. The mpv effects dialog
  offers a global 0–200% strength (default 100%) for adjustable sharpen, CAS,
  denoise, deblock, deband, and soften filters; zero omits these filters and
  the default leaves their prior values unchanged. The mpv path uses FFmpeg's
  `stereo3d` filter for mono, full SBS/TAB, red/cyan (Dubois/gray/half-color/
  color), green/magenta and yellow/blue (gray/half-color/color/Dubois), red/
  green gray anaglyph, and row/column/checkerboard interleaved output from
  manually selected SBS/TAB input. These methods are Linux software output
  formats; interleaving requires a compatible display, and anaglyph requires
  matching glasses. The filter does not provide NVIDIA 3D Vision, shutter-glass
  synchronization, MVC decoding, or guaranteed HDMI frame-packing signaling.
  mpv's **Swap left/right eyes** option reverses the eye-order tag before
  converting the selected SBS/TAB source and is off by default; it does not
  swap the eyes in GStreamer.
  Its `v360` filter supports
  projection, yaw/pitch and pointer-drag mouse-look. Opt-in aspect-ratio
  heuristics guess equirectangular, cubemap 3×2 and cubemap 6×1 from high
  resolution media; dual-fisheye and equi-angular formats remain manual.
  Video > Stereo input layout also offers a one-shot mpv metadata detection
  action for explicit `sbs2l`/`sbs2r` and `ab2l`/`ab2r` source tags. It saves
  that selection like the manual layout choice, preserves right-first ordering
  in FFmpeg `stereo3d`, does not guess when metadata is absent/unsupported,
  and leaves manual selection available. The
  current media_kit `VideoParams` exposes stereo input metadata but no spherical
  projection field, so it cannot make 360 detection metadata-based.
  SBS/TAB extraction to one eye is not stereoscopic output.
- mpv/libavfilter additionally provides opt-in CPU HDR-to-SDR tone mapping and
  grayscale, invert, sharpen, denoise, deblock, deband, soften, and auto-levels
  presets. The SDR tone-map dialog exposes a 50–300 nit `zscale` nominal-peak
  value (default 100); this is not monitor calibration. mpv also offers an
  opt-in HDR10+ ST 2094-40 dynamic tone-map path through libplacebo, plus an
  opt-in YCgCo conversion path using explicit source color metadata. YCgCo
  refuses missing or unsupported matrix/primaries/transfer/range metadata
  rather than guessing and removes any previously applied YCgCo filter before
  reporting the failure, preventing stale conversion on later media. The setting
  remains opt-in and can apply again when supported metadata becomes available.
  HDR10+ requires a working mpv/libplacebo GPU device; it could not be exercised
  in the headless implementation environment. These
  are processing alternatives, not GLSL shader files/stacks or guaranteed
  display/monitor output controls.
- Windows Direct3D/VMR/EVR devices, NVIDIA 3D Vision, Windows exclusive-output
  modes, and Windows-specific renderer/filter plugins have no exact Linux
  parity. Do not copy their UI or claim exact parity.
- VapourSynth supports Linux, while AviSynth-specific Windows integration is
  not a Linux requirement. The mpv backend can load `.vpy` scripts through its
  optional `vapoursynth` filter; scripts must be compatible with mpv's
  streaming frame window. This has not been runtime-tested here. The configured
  Ubuntu 24.04 apt indexes currently have no `vapoursynth` package candidate,
  so do not make it a mandatory `.deb` dependency; use an optional
  user-installed runtime. GStreamer and VLC do not use this script bridge.
- No apt dependency was added for gamma, Gaussian blur/sharpen, or SBS/TAB eye
  extraction: `gstreamer1.0-plugins-bad` already supplies `gaussianblur`, and
  `gstreamer1.0-plugins-good` supplies `videocrop`; both are already declared
  in the `.deb` control file. No new apt package is added for the new mpv
  controls either: they use the existing mpv/FFmpeg path, and the distribution
  `libmpv2` package provides its libplacebo dependency. GPU driver/Vulkan
  availability remains system-specific and is not declared as a mandatory
  `.deb` dependency.
- 360° projection also adds no apt dependency: the existing `libmpv2` runtime
  links to libavfilter, and the existing `ffmpeg` package is already part of
  the `.deb` dependencies. Availability of the `v360` filter depends on the
  installed libavfilter build.
- The mpv software-effect and tone-mapping controls use that same existing
  libavfilter runtime; no apt package was added for them.
- JPEG/BMP capture uses the already-included Dart `image` package; WebP capture
  uses the `.deb`'s existing `ffmpeg` package. No new apt dependency is needed.
- GLSL presets and user-selected shader stacks use the already-declared
  `gstreamer1.0-gl` runtime package and require a functioning OpenGL context.
  GStreamer now has independent ordered pre-resize and post-resize stacks. The
  post-resize GL chain runs after `videoscale` and its output caps filter; it
  remains empty by default, preserving existing playback. Both stacks allow
  up to 16 fragments, 256 KiB per fragment, and 4 MiB total, with reorder and
  reload-after-stop controls. The pre-resize stack is disabled through Off;
  the post-resize stack has its own clear action. Visual shader compilation and
  pre/post output validation remain pending on a Debian/Ubuntu desktop.
- The PDF's SDR monitor luminance and HDR10+ dynamic metadata controls are not
  implemented. Existing mpv HDR-to-SDR and ICC options remain backend-specific;
  no new apt package is added for this stage.
- No new application dependency is proposed in this analysis. The current
  `.deb` already declares `ffmpeg`, `libmpv2`, GStreamer runtime/plugins and
  VLC; native build headers are declared separately in the Linux CI/CMake
  setup. Reuse these only after verifying the selected backend's actual
  capability. If an accepted stage requires another runtime, document its
  exact Debian/Ubuntu apt package and ABI before changing package metadata.

### Manual checks for native Video resize

1. On GStreamer, play normal and non-square-pixel media with resize disabled;
   confirm existing dimensions and appearance remain unchanged. Exercise
   Never, Smaller, Larger, and Always against the configured target and check
   the reported display aspect ratio and crop/rotation composition.
2. Repeat on VLC. Confirm the selected mode takes effect after opening the
   next media item and that the UI explains this when changing settings during
   playback. Verify ordinary playback is unchanged with Never.
3. Test both the Flutter texture and GStreamer GL/Vulkan sinks where available.
   Check that subtitles, controls, fullscreen, and the existing geometry
   settings are unaffected. Compare output texture dimensions and CPU use on
   high-resolution input; this setting does not promise hardware/decode
   acceleration.
4. Use a video with a non-square pixel aspect ratio on both backends and
   verify the displayed picture is not stretched.

### Manual checks for shader stages and color/HDR

1. With GStreamer playback stopped, load visibly distinct fragments into the
   pre-resize and post-resize stacks. Reorder and reload each independently;
   disable the pre-resize stack with Off and use Clear for the post-resize
   stack. Confirm the post-resize stack persists across app restart.
2. Enable resize and use test fragments that mark different image regions.
   Verify the pre-resize stage sees source dimensions and the post-resize stage
   runs after the selected resize. Repeat with resize disabled and on available
   Flutter texture, GL, and Vulkan output paths.
3. Submit a shader with invalid GLSL and verify the playback error is surfaced.
   Confirm the default empty post-resize stack preserves the prior pipeline.
   Visual testing requires the GStreamer OpenGL plugin and a working GL context.
4. Confirm no new apt dependency is required beyond the existing
   `gstreamer1.0-gl`. Recheck existing mpv ICC/HDR and GStreamer color/effect
   controls; this stage does not claim SDR luminance, YCgCo, HDR10+, or
   automatic display-profile parity.

### Manual checks for deinterlacing shortcut

1. On mpv and GStreamer, play interlaced test media and confirm `Ctrl+I`
    toggles the same enabled/disabled setting as **Video > Geometry >
    Deinterlace**. Confirm the menu indicator updates and the setting persists.
2. Remap the key in Keyboard Bindings and verify the new `Ctrl+` key toggles
    deinterlacing, while plain `I` retains its existing hue action. Confirm
    shortcuts do not fire while typing in a text field.
3. On VLC, verify the shortcut reports that deinterlacing is unavailable.
    Auto detection, field-order selection, and hardware/software methods remain
    outside this toggle.

### Stage 4 headless validation

The focused settings and native-backend test suites passed (63 tests),
covering stereo output mappings, explicit stereo metadata detection, 360°
filter-graph construction and conservative projection detection, and native
sink routing. Synthetic FFmpeg inputs successfully executed representative
`stereo3d` anaglyph and column-interleaved outputs and an equirectangular-to-flat
`v360` graph with yaw/pitch. The Linux release build also passed. No source or
package metadata changed, and Stage 4 adds no apt dependency; the existing
`ffmpeg` and `libmpv2` packages remain the relevant runtimes.

This headless environment has no active X11/Wayland display, `mpv` executable,
or GStreamer inspection utility. It cannot verify visual stereo output, 360°
rendering, direct GL/Vulkan sink presentation, GLSL execution, or VapourSynth
script processing. The manual playback checks above remain outstanding on a
Debian/Ubuntu desktop with the applicable display and optional runtimes.
