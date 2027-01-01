import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/linux_system_info.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class PlaybackSystemInfoDialog extends StatefulWidget {
  const PlaybackSystemInfoDialog({super.key});

  @override
  State<PlaybackSystemInfoDialog> createState() =>
      _PlaybackSystemInfoDialogState();
}

class _PlaybackSystemInfoDialogState extends State<PlaybackSystemInfoDialog> {
  final LinuxSystemInfo _systemInfo = const LinuxSystemInfo();
  Future<LinuxMediaInfoSnapshot>? _mediaFuture;
  late final Future<LinuxHostInfoSnapshot> _hostFuture;
  late final Future<PackageInfo> _packageFuture;

  @override
  void initState() {
    super.initState();
    _packageFuture = PackageInfo.fromPlatform();
    _hostFuture = _systemInfo.hostInfo();
    _refreshMedia();
  }

  void _refreshMedia() {
    final media = VideoAndControlController.to.currentVideo.value;
    setState(() {
      _mediaFuture = media == null
          ? null
          : _systemInfo.probeMedia(media.location);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaController = VideoAndControlController.to;
    final nativeController = NativePlaybackBackendController.to;
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FutureBuilder<PackageInfo>(
            future: _packageFuture,
            builder: (context, packageSnapshot) {
              final packageInfo = packageSnapshot.data;
              return Obx(() {
                final backend = SettingsController.to.settings.playbackBackend;
                final currentVideo = mediaController.currentVideo.value;
                final position = backend == PlaybackBackendKind.mpv
                    ? ControlsController.to.videoPosition.value
                    : nativeController.position.value;
                final duration = backend == PlaybackBackendKind.mpv
                    ? ControlsController.to.videoDuration.value
                    : nativeController.duration.value;
                final isPlaying = backend == PlaybackBackendKind.mpv
                    ? mediaController.isVideoPlaying.value
                    : nativeController.isPlaying.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Playback / System Information',
                            style: TextStyle(
                              color: RpColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Refresh',
                          onPressed: _refreshMedia,
                          icon: const Icon(
                            Icons.refresh,
                            color: RpColors.white,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy summary',
                          onPressed: () => _copySummary(
                            backend,
                            currentVideo,
                            position,
                            duration,
                            isPlaying,
                            packageInfo,
                          ),
                          icon: const Icon(Icons.copy, color: RpColors.white),
                        ),
                        IconButton(
                          onPressed: Get.back,
                          icon: const Icon(Icons.close, color: RpColors.white),
                        ),
                      ],
                    ),
                    const Divider(color: RpColors.black_600),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionLabel('Playback'),
                            _InfoRow(
                              label: 'Playback backend',
                              value: _backendName(backend),
                            ),
                            _InfoRow(
                              label: 'Status',
                              value: currentVideo == null
                                  ? 'No media loaded'
                                  : isPlaying
                                  ? 'Playing'
                                  : 'Paused',
                            ),
                            _InfoRow(
                              label: 'Media',
                              value: currentVideo?.location ?? '—',
                            ),
                            _InfoRow(
                              label: 'Position / Duration',
                              value:
                                  '${_formatDuration(position)} / ${_formatDuration(duration)}',
                            ),
                            const Divider(color: RpColors.black_600),
                            _sectionLabel('Media file'),
                            _buildMediaInfo(),
                            const Divider(color: RpColors.black_600),
                            _sectionLabel('System'),
                            _InfoRow(
                              label: 'Operating system',
                              value:
                                  '${Platform.operatingSystem} '
                                  '${Platform.operatingSystemVersion}',
                            ),
                            _InfoRow(
                              label: 'Application',
                              value: packageInfo == null
                                  ? packageSnapshot.hasError
                                        ? 'Unavailable'
                                        : 'Loading…'
                                  : '${packageInfo.appName} '
                                        '${packageInfo.version} '
                                        '(${packageInfo.buildNumber})',
                            ),
                            _InfoRow(
                              label: 'Dart',
                              value: Platform.version.split(' ').first,
                            ),
                            FutureBuilder<LinuxHostInfoSnapshot>(
                              future: _hostFuture,
                              builder: (context, snapshot) {
                                final host = snapshot.data;
                                if (host == null) {
                                  return const _InfoRow(
                                    label: 'Host',
                                    value: 'Loading…',
                                  );
                                }
                                return Column(
                                  children: [
                                    _InfoRow(
                                      label: 'Logical processors',
                                      value: '${host.processorCount}',
                                    ),
                                    _InfoRow(
                                      label: 'Total memory',
                                      value: host.totalMemoryBytes == null
                                          ? 'Unavailable'
                                          : _formatBytes(
                                              host.totalMemoryBytes!,
                                            ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: Get.back,
                        child: Text(
                          LocaleKeys.close.tr,
                          style: const TextStyle(color: RpColors.accent),
                        ),
                      ),
                    ),
                  ],
                );
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMediaInfo() {
    if (_mediaFuture == null) {
      return const _InfoRow(label: 'Metadata', value: 'No local media loaded');
    }
    return FutureBuilder<LinuxMediaInfoSnapshot>(
      future: _mediaFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _InfoRow(label: 'Metadata', value: 'Loading…');
        }
        if (snapshot.hasError) {
          return _InfoRow(
            label: 'Metadata',
            value: snapshot.error is ProcessException
                ? (snapshot.error as ProcessException).message
                : snapshot.error.toString(),
          );
        }
        final info = snapshot.data;
        if (info == null) {
          return const _InfoRow(label: 'Metadata', value: 'Unavailable');
        }
        return Column(
          children: [
            _InfoRow(
              label: 'Container',
              value: info.formatLongName ?? info.formatName ?? 'Unavailable',
            ),
            _InfoRow(label: 'Media duration', value: info.formatDuration()),
            _InfoRow(
              label: 'Bit rate',
              value: info.bitRate == null
                  ? 'Unavailable'
                  : _formatBytes(info.bitRate!, perSecond: true),
            ),
            _InfoRow(
              label: 'Streams',
              value: '${info.streamCount ?? info.streams.length}',
            ),
            for (final stream in info.streams)
              _InfoRow(
                label: 'Stream ${stream.index} ${stream.type}',
                value: _streamDescription(stream),
              ),
          ],
        );
      },
    );
  }

  Future<void> _copySummary(
    PlaybackBackendKind backend,
    VideoOrAudioItem? media,
    Duration? position,
    Duration? duration,
    bool isPlaying,
    PackageInfo? packageInfo,
  ) async {
    final lines = <String>[
      'Playback backend: ${_backendName(backend)}',
      'Status: ${media == null
          ? 'No media loaded'
          : isPlaying
          ? 'Playing'
          : 'Paused'}',
      'Media: ${media?.location ?? '—'}',
      'Position / Duration: ${_formatDuration(position)} / ${_formatDuration(duration)}',
      'Operating system: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      'Application: ${packageInfo == null ? 'Unavailable' : '${packageInfo.appName} ${packageInfo.version} (${packageInfo.buildNumber})'}',
      'Dart: ${Platform.version.split(' ').first}',
    ];
    final host = await _hostFuture;
    lines
      ..add('Logical processors: ${host.processorCount}')
      ..add(
        'Total memory: ${host.totalMemoryBytes == null ? 'Unavailable' : _formatBytes(host.totalMemoryBytes!)}',
      );
    if (_mediaFuture != null) {
      try {
        final info = await _mediaFuture!;
        lines
          ..add(
            'Container: ${info.formatLongName ?? info.formatName ?? 'Unavailable'}',
          )
          ..add('Media duration: ${info.formatDuration()}')
          ..add('Streams: ${info.streamCount ?? info.streams.length}');
        for (final stream in info.streams) {
          lines.add(
            'Stream ${stream.index} ${stream.type}: ${_streamDescription(stream)}',
          );
        }
      } on Exception catch (error) {
        lines.add('Media metadata: ${error.toString()}');
      }
    }
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
  }

  static String _streamDescription(LinuxMediaStreamInfo stream) {
    final details = <String>[
      if (stream.codecName != null) 'codec ${stream.codecName}',
      if (stream.profile != null) stream.profile!,
      if (stream.width != null && stream.height != null)
        '${stream.width}x${stream.height}',
      if (stream.sampleRate != null) '${stream.sampleRate} Hz',
      if (stream.channels != null) '${stream.channels} channels',
      if (stream.channelLayout != null) stream.channelLayout!,
      if (stream.language != null) 'lang ${stream.language}',
      if (stream.title != null) stream.title!,
      if (stream.bitRate != null)
        _formatBytes(stream.bitRate!, perSecond: true),
    ];
    return details.isEmpty ? 'Details unavailable' : details.join(', ');
  }

  static Widget _sectionLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      label,
      style: const TextStyle(
        color: RpColors.accent,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  static String _backendName(PlaybackBackendKind backend) => switch (backend) {
    PlaybackBackendKind.mpv => 'mpv',
    PlaybackBackendKind.gstreamer => 'GStreamer',
    PlaybackBackendKind.vlc => 'VLC',
  };

  static String _formatDuration(Duration? duration) {
    if (duration == null) return '—';
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return hours > 0
        ? '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}'
        : '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  static String _formatBytes(int bytes, {bool perSecond = false}) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    final digits = value >= 10 ? 1 : 2;
    return '${value.toStringAsFixed(digits)} ${units[unit]}'
        '${perSecond ? '/s' : ''}';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              label,
              style: const TextStyle(color: RpColors.white_300),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(color: RpColors.white),
            ),
          ),
        ],
      ),
    );
  }
}
