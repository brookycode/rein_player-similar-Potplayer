import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/audio_equalizer_controller.dart';
import 'package:rein_player/features/playback/controller/audio_output_controller.dart';
import 'package:rein_player/features/playback/controller/audio_processing_controller.dart';
import 'package:rein_player/features/playback/controller/audio_track_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/playback/models/audio_equalizer_preset.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/controller/subtitle_styling_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/settings/views/subtitle_settings_modal.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/linux_system_volume.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum ControlPanelInitialTab { audio, video, subtitles, playback }

class ControlPanelModal extends StatelessWidget {
  const ControlPanelModal({
    this.initialTab = ControlPanelInitialTab.audio,
    super.key,
  });

  final ControlPanelInitialTab initialTab;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    return DefaultTabController(
      initialIndex: initialTab.index,
      length: 4,
      child: Dialog(
        backgroundColor: RpColors.gray_900,
        child: SizedBox(
          width: viewport.width < 600 ? viewport.width * 0.92 : 520,
          height: viewport.height < 640 ? viewport.height * 0.82 : 500,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        LocaleKeys.menuControlPanel.tr,
                        style: const TextStyle(
                          color: RpColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.close.tr,
                      onPressed: Get.back,
                      icon: const Icon(Icons.close, color: RpColors.white),
                    ),
                  ],
                ),
                TabBar(
                  indicatorColor: RpColors.accent,
                  labelColor: RpColors.accent,
                  unselectedLabelColor: RpColors.white_300,
                  tabs: [
                    Tab(text: LocaleKeys.menuAudio.tr),
                    Tab(text: LocaleKeys.menuVideo.tr),
                    Tab(text: LocaleKeys.menuSubtitles.tr),
                    Tab(text: LocaleKeys.menuPlayback.tr),
                  ],
                ),
                const SizedBox(height: 12),
                const Expanded(
                  child: TabBarView(
                    children: [
                      _AudioTab(),
                      _VideoTab(),
                      _SubtitleTab(),
                      _PlaybackTab(),
                    ],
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
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioTab extends StatelessWidget {
  const _AudioTab();

  @override
  Widget build(BuildContext context) {
    final audioController = AudioTrackController.to;
    final equalizerController = Get.isRegistered<AudioEqualizerController>()
        ? AudioEqualizerController.to
        : Get.put(AudioEqualizerController());
    final volumeController = VolumeController.to;
    final supportsExternalAudio =
        SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv;

    return Column(
      children: [
        Obx(() {
          final volume = volumeController.currentVolume.value;
          final hasVideo =
              VideoAndControlController.to.currentVideoUrl.isNotEmpty;
          return Row(
            children: [
              SizedBox(
                width: 88,
                child: Text(
                  LocaleKeys.controlPanelVolume.tr,
                  style: const TextStyle(color: RpColors.white),
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.kbdToggleMute.tr,
                onPressed: volumeController.toggleVolumeMuteState,
                icon: Icon(
                  volume == 0 ? Icons.volume_off : Icons.volume_up,
                  color: RpColors.white_300,
                ),
              ),
              Expanded(
                child: Slider(
                  value: volume.clamp(0.0, 1.0),
                  min: 0,
                  max: 1,
                  divisions: 100,
                  activeColor: RpColors.accent,
                  onChanged: hasVideo
                      ? (value) => volumeController.updateVolume(value)
                      : null,
                  onChangeEnd: hasVideo
                      ? (_) => volumeController.dumpVolumeToStorage()
                      : null,
                ),
              ),
              SizedBox(
                width: 42,
                child: Text(
                  '${(volume * 100).round()}%',
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: RpColors.white_300),
                ),
              ),
            ],
          );
        }),
        if (Platform.isLinux) const _AudioOutputSelector(),
        if (Platform.isLinux) const _SystemVolumeControl(),
        if (Platform.isLinux) const _AudioProcessingControls(),
        if (supportsExternalAudio)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: audioController.loadExternalAudio,
              icon: const Icon(Icons.audio_file),
              label: Text(LocaleKeys.menuLoadExternalAudio.tr),
            ),
          ),
        const Divider(color: RpColors.white_300),
        Expanded(
          child: Obx(() {
            final tracks = audioController.availableAudioTracks;
            return ListView(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    LocaleKeys.controlPanelUseEqualizer.tr,
                    style: const TextStyle(color: RpColors.white),
                  ),
                  value: equalizerController.enabled.value,
                  activeThumbColor: RpColors.accent,
                  onChanged: (value) => unawaited(
                    _runEqualizerAction(
                      () => equalizerController.setEnabled(value),
                    ),
                  ),
                ),
                DropdownButton<String>(
                  isExpanded: true,
                  value: equalizerController.selectedPreset.value,
                  hint: Text(LocaleKeys.controlPanelEqualizerPreset.tr),
                  items: [
                    for (final preset in AudioEqualizerPreset.values)
                      DropdownMenuItem(
                        value: preset.id,
                        child: Text(preset.name),
                      ),
                    if (equalizerController.selectedPreset.value == 'custom')
                      const DropdownMenuItem(
                        value: 'custom',
                        child: Text('Custom'),
                      ),
                  ],
                  onChanged: (preset) {
                    if (preset != null && preset != 'custom') {
                      unawaited(
                        _runEqualizerAction(
                          () => equalizerController.selectPreset(preset),
                        ),
                      );
                    }
                  },
                ),
                for (
                  var index = 0;
                  index < equalizerController.gains.length;
                  index++
                )
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _equalizerFrequencyLabel(
                        AudioEqualizerPreset.bandFrequencies[index],
                      ),
                      style: const TextStyle(color: RpColors.white),
                    ),
                    subtitle: Slider(
                      value: equalizerController.gains[index],
                      min: -20,
                      max: 20,
                      divisions: 80,
                      activeColor: RpColors.accent,
                      onChanged: equalizerController.enabled.value
                          ? (value) =>
                                equalizerController.setBandGain(index, value)
                          : null,
                      onChangeEnd: equalizerController.enabled.value
                          ? (_) => unawaited(
                              _runEqualizerAction(
                                equalizerController.applyAndSaveCustomGains,
                              ),
                            )
                          : null,
                    ),
                    trailing: SizedBox(
                      width: 52,
                      child: Text(
                        '${equalizerController.gains[index].toStringAsFixed(1)} dB',
                        textAlign: TextAlign.end,
                        style: const TextStyle(color: RpColors.white_300),
                      ),
                    ),
                  ),
                const Divider(color: RpColors.white_300),
                if (tracks.isEmpty)
                  ListTile(
                    dense: true,
                    title: Text(
                      LocaleKeys.menuNoAdditionalTracks.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ),
                for (final track in tracks)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      audioController.isTrackSelected(track)
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: RpColors.accent,
                    ),
                    title: Text(
                      audioController.getAudioTrackDisplayName(track),
                      style: const TextStyle(color: RpColors.white),
                    ),
                    onTap: () => audioController.selectAudioTrack(track),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }

  String _equalizerFrequencyLabel(double frequency) => frequency >= 1000
      ? '${(frequency / 1000).toStringAsFixed(frequency % 1000 == 0 ? 0 : 1)} kHz'
      : '${frequency.round()} Hz';

  Future<void> _runEqualizerAction(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException catch (error) {
      RpSnackbar.error(message: error.message ?? error.code);
    } on StateError catch (error) {
      RpSnackbar.error(message: error.message);
    } on UnsupportedError catch (error) {
      RpSnackbar.error(message: error.message ?? error.toString());
    } on ArgumentError catch (error) {
      RpSnackbar.error(message: error.message ?? error.toString());
    }
  }
}

class _AudioProcessingControls extends StatelessWidget {
  const _AudioProcessingControls();

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AudioProcessingController>()
        ? AudioProcessingController.to
        : Get.put(AudioProcessingController());
    return GetBuilder<SettingsController>(
      builder: (settingsController) {
        final settings = settingsController.settings;
        final backend = settings.playbackBackend;
        return ExpansionTile(
          tilePadding: EdgeInsets.zero,
          collapsedIconColor: RpColors.white_300,
          iconColor: RpColors.accent,
          title: const Text(
            'Audio processing',
            style: TextStyle(color: RpColors.white),
          ),
          subtitle: backend == PlaybackBackendKind.mpv
              ? const Text(
                  'mpv/Linux processing',
                  style: TextStyle(color: RpColors.white_300, fontSize: 12),
                )
              : const Text(
                  'Available for mpv; GStreamer/VLC paths are unchanged',
                  style: TextStyle(color: RpColors.white_300, fontSize: 12),
                ),
          children: [
            DropdownButtonFormField<AudioChannelMode>(
              isExpanded: true,
              initialValue: settings.audioChannelMode,
              dropdownColor: RpColors.gray_900,
              decoration: const InputDecoration(
                labelText: 'Channel mode',
                labelStyle: TextStyle(color: RpColors.white_300),
              ),
              items: const [
                DropdownMenuItem(
                  value: AudioChannelMode.both,
                  child: Text('Both'),
                ),
                DropdownMenuItem(
                  value: AudioChannelMode.left,
                  child: Text('Left channel'),
                ),
                DropdownMenuItem(
                  value: AudioChannelMode.right,
                  child: Text('Right channel'),
                ),
                DropdownMenuItem(
                  value: AudioChannelMode.swap,
                  child: Text('Swap stereo channels'),
                ),
              ],
              onChanged: backend == PlaybackBackendKind.mpv
                  ? (value) => unawaited(
                      _updateProcessing(controller, channelMode: value),
                    )
                  : null,
            ),
            _AudioSlider(
              label: 'Audio sync',
              value: settings.audioSyncMs.toDouble(),
              min: Settings.minAudioSyncMs.toDouble(),
              max: Settings.maxAudioSyncMs.toDouble(),
              divisions: 100,
              valueLabel: '${settings.audioSyncMs} ms',
              enabled: backend == PlaybackBackendKind.mpv,
              onChanged: (value) => unawaited(
                _updateProcessing(controller, syncMs: value.round()),
              ),
            ),
            _AudioSlider(
              label: 'Left balance',
              value: settings.audioLeftBalancePercent.toDouble(),
              min: Settings.minAudioBalancePercent.toDouble(),
              max: Settings.maxAudioBalancePercent.toDouble(),
              divisions: 40,
              valueLabel: '${settings.audioLeftBalancePercent}%',
              enabled: backend == PlaybackBackendKind.mpv,
              onChanged: (value) => unawaited(
                _updateProcessing(
                  controller,
                  leftBalancePercent: value.round(),
                ),
              ),
            ),
            _AudioSlider(
              label: 'Right balance',
              value: settings.audioRightBalancePercent.toDouble(),
              min: Settings.minAudioBalancePercent.toDouble(),
              max: Settings.maxAudioBalancePercent.toDouble(),
              divisions: 40,
              valueLabel: '${settings.audioRightBalancePercent}%',
              enabled: backend == PlaybackBackendKind.mpv,
              onChanged: (value) => unawaited(
                _updateProcessing(
                  controller,
                  rightBalancePercent: value.round(),
                ),
              ),
            ),
            DropdownButtonFormField<AudioOutputLayout>(
              isExpanded: true,
              initialValue: settings.audioOutputLayout,
              dropdownColor: RpColors.gray_900,
              decoration: const InputDecoration(
                labelText: 'Output layout',
                labelStyle: TextStyle(color: RpColors.white_300),
              ),
              items: const [
                DropdownMenuItem(
                  value: AudioOutputLayout.sameAsInput,
                  child: Text('Same as input'),
                ),
                DropdownMenuItem(
                  value: AudioOutputLayout.mono,
                  child: Text('1.0 Mono'),
                ),
                DropdownMenuItem(
                  value: AudioOutputLayout.stereo,
                  child: Text('2.0 Stereo'),
                ),
                DropdownMenuItem(
                  value: AudioOutputLayout.quad,
                  child: Text('4.0 Quad'),
                ),
                DropdownMenuItem(
                  value: AudioOutputLayout.surround5_1,
                  child: Text('5.1 Surround'),
                ),
                DropdownMenuItem(
                  value: AudioOutputLayout.surround7_1,
                  child: Text('7.1 Surround'),
                ),
              ],
              onChanged: backend == PlaybackBackendKind.mpv
                  ? (value) => unawaited(
                      _updateProcessing(controller, outputLayout: value),
                    )
                  : null,
            ),
            DropdownButtonFormField<AudioSampleRateMode>(
              isExpanded: true,
              initialValue: settings.audioSampleRateMode,
              dropdownColor: RpColors.gray_900,
              decoration: const InputDecoration(
                labelText: 'Sample rate',
                labelStyle: TextStyle(color: RpColors.white_300),
              ),
              items: const [
                DropdownMenuItem(
                  value: AudioSampleRateMode.sameAsInput,
                  child: Text('Same as input'),
                ),
                DropdownMenuItem(
                  value: AudioSampleRateMode.hz32000,
                  child: Text('32000 Hz'),
                ),
                DropdownMenuItem(
                  value: AudioSampleRateMode.hz44100,
                  child: Text('44100 Hz'),
                ),
                DropdownMenuItem(
                  value: AudioSampleRateMode.hz48000,
                  child: Text('48000 Hz'),
                ),
                DropdownMenuItem(
                  value: AudioSampleRateMode.hz96000,
                  child: Text('96000 Hz'),
                ),
              ],
              onChanged: backend == PlaybackBackendKind.mpv
                  ? (value) => unawaited(
                      _updateProcessing(controller, sampleRateMode: value),
                    )
                  : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Voice removal',
                style: TextStyle(color: RpColors.white),
              ),
              value: settings.audioVoiceRemovalEnabled,
              activeThumbColor: RpColors.accent,
              onChanged: backend == PlaybackBackendKind.mpv
                  ? (value) => unawaited(
                      _updateProcessing(controller, voiceRemovalEnabled: value),
                    )
                  : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Voice emphasis',
                style: TextStyle(color: RpColors.white),
              ),
              value: settings.audioVoiceEmphasisEnabled,
              activeThumbColor: RpColors.accent,
              onChanged: backend == PlaybackBackendKind.mpv
                  ? (value) => unawaited(
                      _updateProcessing(
                        controller,
                        voiceEmphasisEnabled: value,
                      ),
                    )
                  : null,
            ),
            _AudioSlider(
              label: 'Audio pitch',
              value: settings.audioPitchPercent.toDouble(),
              min: Settings.minAudioPitchPercent.toDouble(),
              max: Settings.maxAudioPitchPercent.toDouble(),
              divisions: 30,
              valueLabel: '${settings.audioPitchPercent}%',
              enabled: backend == PlaybackBackendKind.mpv,
              onChanged: (value) => unawaited(
                _updateProcessing(controller, pitchPercent: value.round()),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: backend == PlaybackBackendKind.mpv
                    ? () => unawaited(controller.reset())
                    : null,
                child: const Text('Reset audio processing'),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateProcessing(
    AudioProcessingController controller, {
    AudioChannelMode? channelMode,
    int? syncMs,
    int? leftBalancePercent,
    int? rightBalancePercent,
    AudioOutputLayout? outputLayout,
    AudioSampleRateMode? sampleRateMode,
    bool? voiceRemovalEnabled,
    bool? voiceEmphasisEnabled,
    int? pitchPercent,
  }) async {
    try {
      await SettingsController.to.updateAudioProcessing(
        channelMode: channelMode,
        syncMs: syncMs,
        leftBalancePercent: leftBalancePercent,
        rightBalancePercent: rightBalancePercent,
        outputLayout: outputLayout,
        sampleRateMode: sampleRateMode,
        voiceRemovalEnabled: voiceRemovalEnabled,
        voiceEmphasisEnabled: voiceEmphasisEnabled,
        pitchPercent: pitchPercent,
      );
      await controller.applyAll();
    } on ArgumentError catch (error) {
      RpSnackbar.error(message: error.message?.toString() ?? error.toString());
    } on StateError catch (error) {
      RpSnackbar.error(message: error.message);
    }
  }
}

class _AudioSlider extends StatelessWidget {
  const _AudioSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.valueLabel,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String valueLabel;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        '$label: $valueLabel',
        style: const TextStyle(color: RpColors.white),
      ),
      subtitle: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        activeColor: RpColors.accent,
        onChanged: enabled ? onChanged : null,
      ),
    );
  }
}

class _AudioOutputSelector extends StatefulWidget {
  const _AudioOutputSelector();

  @override
  State<_AudioOutputSelector> createState() => _AudioOutputSelectorState();
}

class _AudioOutputSelectorState extends State<_AudioOutputSelector> {
  late final AudioOutputController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<AudioOutputController>()
        ? AudioOutputController.to
        : Get.put(AudioOutputController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_controller.refreshDevices());
    });
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final backend = SettingsController.to.settings.playbackBackend;
    final defaultId = backend == PlaybackBackendKind.mpv ? 'auto' : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 132,
              child: Text(
                LocaleKeys.controlPanelAudioOutput.tr,
                style: const TextStyle(color: RpColors.white),
              ),
            ),
            Expanded(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _controller.selectedDeviceId.value,
                items: [
                  for (final device in _controller.devices)
                    DropdownMenuItem(
                      value: device.id,
                      enabled: device.isAvailable,
                      child: Text(
                        device.id == defaultId
                            ? LocaleKeys.controlPanelDefaultAudioOutput.tr
                            : device.isAvailable
                            ? device.name
                            : '${LocaleKeys.controlPanelUnavailableAudioOutput.tr}: ${device.name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _controller.isLoading.value
                    ? null
                    : (deviceId) {
                        if (deviceId != null) {
                          unawaited(_selectDevice(deviceId));
                        }
                      },
              ),
            ),
            IconButton(
              tooltip: LocaleKeys.controlPanelRefreshAudioOutputs.tr,
              onPressed: _controller.isLoading.value
                  ? null
                  : () => unawaited(_controller.refreshDevices()),
              icon: _controller.isLoading.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
            ),
          ],
        ),
        if (backend != PlaybackBackendKind.mpv)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              LocaleKeys.controlPanelAudioOutputNextMedia.tr,
              style: const TextStyle(color: RpColors.white_300, fontSize: 11),
            ),
          ),
        if (_controller.error.value.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _controller.error.value,
              style: const TextStyle(color: Colors.orangeAccent),
            ),
          ),
      ],
    );
  });

  Future<void> _selectDevice(String deviceId) async {
    try {
      await _controller.selectDevice(deviceId);
    } on PlatformException catch (error) {
      RpSnackbar.error(message: error.message ?? error.code);
    } on StateError catch (error) {
      RpSnackbar.error(message: error.message);
    } on ArgumentError catch (error) {
      RpSnackbar.error(message: error.message ?? error.toString());
    }
  }
}

class _SystemVolumeControl extends StatefulWidget {
  const _SystemVolumeControl();

  @override
  State<_SystemVolumeControl> createState() => _SystemVolumeControlState();
}

class _SystemVolumeControlState extends State<_SystemVolumeControl> {
  final _systemVolume = LinuxSystemVolume();
  int? _volume;
  String _error = '';
  bool _isBusy = true;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          SizedBox(
            width: 132,
            child: Text(
              LocaleKeys.controlPanelSystemVolume.tr,
              style: const TextStyle(color: RpColors.white),
            ),
          ),
          IconButton(
            tooltip: LocaleKeys.controlPanelRefreshAudioOutputs.tr,
            onPressed: _isBusy ? null : () => unawaited(_refresh()),
            icon: const Icon(Icons.refresh),
          ),
          Expanded(
            child: Slider(
              value: (_volume ?? 0).toDouble(),
              min: 0,
              max: 100,
              divisions: 100,
              activeColor: RpColors.accent,
              onChanged: _isBusy || _volume == null
                  ? null
                  : (value) => setState(() => _volume = value.round()),
              onChangeEnd: _isBusy || _volume == null
                  ? null
                  : (value) => unawaited(_setVolume(value.round())),
            ),
          ),
          SizedBox(
            width: 42,
            child: Text(
              _volume == null ? '—' : '$_volume%',
              textAlign: TextAlign.end,
              style: const TextStyle(color: RpColors.white_300),
            ),
          ),
        ],
      ),
      if (_error.isNotEmpty)
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${LocaleKeys.controlPanelSystemVolumeUnavailable.tr} $_error',
            style: const TextStyle(color: Colors.orangeAccent),
          ),
        ),
    ],
  );

  Future<void> _refresh() async {
    setState(() {
      _isBusy = true;
      _error = '';
    });
    try {
      final volume = await _systemVolume.readPercent();
      if (!mounted) return;
      setState(() => _volume = volume);
    } on ProcessException catch (error) {
      _showVolumeError(error.message);
    } on StateError catch (error) {
      _showVolumeError(error.message);
    } on FormatException catch (error) {
      _showVolumeError(error.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _setVolume(int volume) async {
    setState(() {
      _isBusy = true;
      _error = '';
    });
    try {
      await _systemVolume.setPercent(volume);
      if (mounted) setState(() => _volume = volume);
    } on ProcessException catch (error) {
      _showVolumeError(error.message);
    } on StateError catch (error) {
      _showVolumeError(error.message);
    } on FormatException catch (error) {
      _showVolumeError(error.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showVolumeError(String error) {
    if (mounted) setState(() => _error = error);
  }
}

class _VideoTab extends StatelessWidget {
  const _VideoTab();

  @override
  Widget build(BuildContext context) {
    final controller = VideoProcessingController.to;
    return Obx(
      () => Column(
        children: [
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelBrightness.tr,
            value: controller.brightness.value,
            min: -100,
            max: 100,
            onChanged: (value) => controller.updateValues(brightness: value),
            onChangeEnd: (_) => controller.save(),
          ),
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelContrast.tr,
            value: controller.contrast.value,
            min: -100,
            max: 100,
            onChanged: (value) => controller.updateValues(contrast: value),
            onChangeEnd: (_) => controller.save(),
          ),
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelSaturation.tr,
            value: controller.saturation.value,
            min: -100,
            max: 100,
            onChanged: (value) => controller.updateValues(saturation: value),
            onChangeEnd: (_) => controller.save(),
          ),
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelHue.tr,
            value: controller.hue.value,
            min: -180,
            max: 180,
            onChanged: (value) => controller.updateValues(hue: value),
            onChangeEnd: (_) => controller.save(),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: controller.reset,
              icon: const Icon(Icons.restore),
              label: Text(LocaleKeys.controlPanelReset.tr),
              style: TextButton.styleFrom(foregroundColor: RpColors.white_300),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubtitleTab extends StatelessWidget {
  const _SubtitleTab();

  @override
  Widget build(BuildContext context) {
    final subtitleController = SubtitleController.to;
    final stylingController = Get.isRegistered<SubtitleStylingController>()
        ? SubtitleStylingController.to
        : Get.put(SubtitleStylingController());
    final isMpv =
        SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv;

    return Column(
      children: [
        Obx(
          () => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              LocaleKeys.menuSubtitles.tr,
              style: const TextStyle(color: RpColors.white),
            ),
            value: subtitleController.isSubtitleEnabled.value,
            activeThumbColor: RpColors.accent,
            onChanged: (_) => subtitleController.toggleSubtitle(),
          ),
        ),
        const Divider(color: RpColors.white_300),
        Expanded(
          child: Obx(() {
            final currentTrack = subtitleController.currentSubtitleTrack.value;
            final tracks = subtitleController.availableSubtitleTracks;
            return ListView(
              children: [
                if (isMpv)
                  _subtitleTrackTile(
                    track: SubtitleTrack.auto(),
                    title: LocaleKeys.menuSubtitleTrackAuto.tr,
                    currentTrack: currentTrack,
                    onSelected: subtitleController.selectSubtitleTrack,
                  ),
                _subtitleTrackTile(
                  track: SubtitleTrack.no(),
                  title: LocaleKeys.menuDisableSubtitle.tr,
                  currentTrack: currentTrack,
                  onSelected: subtitleController.selectSubtitleTrack,
                ),
                for (final track in tracks)
                  if (track.id != SubtitleTrack.no().id &&
                      track.id != SubtitleTrack.auto().id)
                    _subtitleTrackTile(
                      track: track,
                      title: SubtitleController.subtitleTrackDisplayName(track),
                      currentTrack: currentTrack,
                      onSelected: subtitleController.selectSubtitleTrack,
                    ),
                if (tracks.isEmpty && !isMpv)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      LocaleKeys.menuNoAdditionalTracks.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ),
              ],
            );
          }),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            IconButton(
              tooltip: LocaleKeys.controlPanelMoveSubtitleUp.tr,
              onPressed: stylingController.moveUp,
              icon: const Icon(Icons.keyboard_arrow_up),
            ),
            IconButton(
              tooltip: LocaleKeys.controlPanelMoveSubtitleDown.tr,
              onPressed: stylingController.moveDown,
              icon: const Icon(Icons.keyboard_arrow_down),
            ),
            IconButton(
              tooltip: LocaleKeys.controlPanelMoveSubtitleLeft.tr,
              onPressed: stylingController.moveLeft,
              icon: const Icon(Icons.keyboard_arrow_left),
            ),
            IconButton(
              tooltip: LocaleKeys.controlPanelMoveSubtitleRight.tr,
              onPressed: stylingController.moveRight,
              icon: const Icon(Icons.keyboard_arrow_right),
            ),
            IconButton(
              tooltip: LocaleKeys.menuSubtitleSyncEarlier.tr,
              onPressed: subtitleController.showSubtitleEarlier,
              icon: const Icon(Icons.fast_rewind),
            ),
            IconButton(
              tooltip: LocaleKeys.menuSubtitleSyncLater.tr,
              onPressed: subtitleController.showSubtitleLater,
              icon: const Icon(Icons.fast_forward),
            ),
            IconButton(
              tooltip: LocaleKeys.menuSubtitleSyncReset.tr,
              onPressed: subtitleController.resetSubtitleSync,
              icon: const Icon(Icons.restart_alt),
            ),
            TextButton.icon(
              onPressed: () => Get.dialog(const SubtitleSettingsModal()),
              icon: const Icon(Icons.text_fields),
              label: Text(LocaleKeys.menuSubtitleSettings.tr),
            ),
          ],
        ),
      ],
    );
  }

  Widget _subtitleTrackTile({
    required SubtitleTrack track,
    required String title,
    required SubtitleTrack? currentTrack,
    required ValueChanged<SubtitleTrack> onSelected,
  }) {
    final selected = currentTrack?.id == track.id;
    return ListTile(
      dense: true,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: RpColors.accent,
      ),
      title: Text(title, style: const TextStyle(color: RpColors.white)),
      onTap: () => onSelected(track),
    );
  }
}

class _PlaybackTab extends StatelessWidget {
  const _PlaybackTab();

  @override
  Widget build(BuildContext context) {
    final controls = ControlsController.to;
    final speedController = PlaybackSpeedController.to;

    return Column(
      children: [
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: controls.seekBackward,
              icon: const Icon(Icons.fast_rewind),
              label: Text(LocaleKeys.kbdSeekBackward.tr),
            ),
            TextButton.icon(
              onPressed: controls.seekForward,
              icon: const Icon(Icons.fast_forward),
              label: Text(LocaleKeys.kbdSeekForward.tr),
            ),
          ],
        ),
        const Divider(color: RpColors.white_300),
        const SizedBox(height: 12),
        Text(
          LocaleKeys.controlPanelPlaybackSpeed.tr,
          style: const TextStyle(color: RpColors.white),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: LocaleKeys.kbdDecreaseSpeed.tr,
                onPressed: speedController.decreaseSpeed,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 72,
                child: Text(
                  speedController.speedText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: RpColors.white, fontSize: 18),
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.kbdIncreaseSpeed.tr,
                onPressed: speedController.increaseSpeed,
                icon: const Icon(Icons.add),
              ),
              IconButton(
                tooltip: LocaleKeys.controlPanelReset.tr,
                onPressed: () => speedController.updateSpeed(1.0),
                icon: const Icon(Icons.replay),
              ),
            ],
          ),
        ),
        const Spacer(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: ABLoopController.to.showAddSegmentModal,
            icon: const Icon(Icons.add),
            label: Text(LocaleKeys.menuAddSegmentAtCurrentPosition.tr),
          ),
        ),
      ],
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.onChangeEnd,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: const TextStyle(color: RpColors.white)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: (max - min).round(),
            activeColor: RpColors.accent,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            value.round().toString(),
            textAlign: TextAlign.end,
            style: const TextStyle(color: RpColors.white_300),
          ),
        ),
      ],
    );
  }
}
