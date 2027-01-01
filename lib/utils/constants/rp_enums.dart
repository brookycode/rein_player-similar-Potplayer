enum PlaylistType {
  defaultPlaylistType,
  potPlayerPlaylistType,
}

enum DoubleClickAction {
  toggleWindowSize,
  playPause,
}

enum MouseClickAction {
  doNothing,
  switchToPlayer,
  toggleWindowSize,
  playPause,
}

enum MouseWheelAction {
  volume,
  seek,
}

enum AppThemePreference {
  dark,
  light,
  system,
}

enum SeekMode {
  adaptive,
  fixed,
}

enum PlaylistLoadBehavior {
  clearAndReplace,
  appendToExisting,
}

enum ActionContext { player, playlist }

enum PlaylistEndBehavior {
  showHomeScreen,
  shutdown,
}

enum PlaybackRepeatMode {
  off,
  playlist,
  currentItem,
}

enum AudioTimeStretchMode {
  preservePitch,
  shiftPitch,
  rubberband,
  ffmpegAtempo,
}

enum AudioChannelMode {
  both,
  left,
  right,
  swap,
}

enum AudioOutputLayout {
  sameAsInput,
  mono,
  stereo,
  quad,
  surround5_1,
  surround7_1,
}

enum AudioSampleRateMode {
  sameAsInput,
  hz32000,
  hz44100,
  hz48000,
  hz96000,
}

enum DiscResumeBehavior {
  resumeAutomatically,
  prompt,
  startFromBeginning,
}

enum SkinLogoPosition {
  center,
  tile,
  stretch,
  fit,
}

enum StayOnTopMode {
  never,
  whenMediaOpen,
  always,
  whilePlaying,
}

enum SubtitleAutoLoadMode {
  off,
  exact,
  fuzzy,
  all,
}

extension SubtitleAutoLoadModeMpvValue on SubtitleAutoLoadMode {
  String get mpvValue => switch (this) {
        SubtitleAutoLoadMode.off => 'no',
        SubtitleAutoLoadMode.exact => 'exact',
        SubtitleAutoLoadMode.fuzzy => 'fuzzy',
        SubtitleAutoLoadMode.all => 'all',
      };
}

enum OpenFileFilter {
  supported,
  video,
  audio,
  playlists,
  all,
}

enum DefaultOpenAction {
  files,
  url,
  folder,
  navigator,
}

enum NavigatorWindowSizePreset {
  automatic,
  size640x480,
  size800x600,
  size1024x768,
  size1280x1024,
  size1920x1080,
  fullscreen,
  custom,
}

enum NavigatorFileView { list, tiles, details, thumbnails }

enum VideoFrameImageFormat {
  png,
  jpeg,
  bmp,
  webp,
}

enum VideoFrameSequenceIntervalMode {
  milliseconds,
  frames,
}

extension VideoFrameImageFormatFileExtension on VideoFrameImageFormat {
  String get fileExtension => switch (this) {
        VideoFrameImageFormat.png => 'png',
        VideoFrameImageFormat.jpeg => 'jpg',
        VideoFrameImageFormat.bmp => 'bmp',
        VideoFrameImageFormat.webp => 'webp',
      };
}
