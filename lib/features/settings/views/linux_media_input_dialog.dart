import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/linux_video_devices.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class _LinuxDeviceSettingsSelection {
  const _LinuxDeviceSettingsSelection({
    required this.enableTimeshift,
    required this.audioCaptureDevice,
  });

  final bool enableTimeshift;
  final LinuxAudioCaptureDevice? audioCaptureDevice;
}

class LinuxMediaInputDialog {
  LinuxMediaInputDialog._();

  static Future<void> showVideoDevices(
    BuildContext context, {
    required bool analogTuner,
  }) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    late final List<LinuxVideoDevice> devices;
    try {
      devices = await LinuxVideoDevice.list(tunersOnly: analogTuner);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.linuxDeviceControlsUnavailable.trParams({
          'error': error.toString(),
        }),
      );
      return;
    }
    if (!context.mounted) return;
    var selectedPath = devices.isEmpty ? null : devices.first.path;
    LinuxAudioCaptureDevice? selectedAudioCaptureDevice;
    var enableTimeshift = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            analogTuner
                ? LocaleKeys.menuOpenAnalogTv.tr
                : LocaleKeys.menuOpenVideoDevice.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  analogTuner
                      ? LocaleKeys.linuxAnalogTunerNote.tr
                      : LocaleKeys.linuxVideoDeviceNote.tr,
                  style: const TextStyle(color: RpColors.white_300),
                ),
                const SizedBox(height: 8),
                if (devices.isEmpty)
                  Text(
                    (analogTuner
                            ? LocaleKeys.linuxNoAnalogTuners
                            : LocaleKeys.linuxNoVideoDevices)
                        .tr,
                    style: const TextStyle(color: RpColors.white_300),
                  )
                else
                  RadioGroup<String>(
                    groupValue: selectedPath,
                    onChanged: (value) => setState(() => selectedPath = value),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: devices
                          .map(
                            (device) => RadioListTile<String>(
                              value: device.path,
                              title: Text(
                                '${device.name} (${device.path})',
                                style: const TextStyle(color: RpColors.white),
                              ),
                              subtitle: Text(
                                LocaleKeys.linuxDeviceDriver.trParams({
                                  'driver': device.driver,
                                }),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: selectedPath == null
                  ? null
                  : () async {
                      final device = devices.firstWhere(
                        (candidate) => candidate.path == selectedPath,
                      );
                      final selection = await _showDeviceControls(
                        context,
                        device,
                        analogTuner: analogTuner,
                      );
                      if (dialogContext.mounted) {
                        setState(() {
                          selectedAudioCaptureDevice =
                              selection?.audioCaptureDevice;
                          enableTimeshift = selection?.enableTimeshift ?? false;
                        });
                      }
                    },
              child: Text(LocaleKeys.linuxDeviceSettings.tr),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.cancel.tr),
            ),
            ElevatedButton(
              onPressed: selectedPath == null
                  ? null
                  : () async {
                      try {
                        await ControlsController.to.openLinuxVideoDevice(
                          selectedPath!,
                          audioCaptureDevice: selectedAudioCaptureDevice?.id,
                          enableTimeshift: enableTimeshift,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxMediaInputFailed.trParams({
                            'error': error.toString(),
                          }),
                        );
                      }
                    },
              child: Text(LocaleKeys.navigatorOpen.tr),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showDeviceSettings(BuildContext context) =>
      showVideoDevices(context, analogTuner: false);

  static Future<_LinuxDeviceSettingsSelection?> _showDeviceControls(
    BuildContext context,
    LinuxVideoDevice device, {
    required bool analogTuner,
  }) async {
    var controls = LinuxVideoDevice.readControls(device.path);
    final videoModes = LinuxVideoDevice.readVideoModes(device.path);
    final backend = SettingsController.to.settings.playbackBackend;
    var audioCaptureDevices = backend == PlaybackBackendKind.gstreamer
        ? NativePlaybackBackendController.to.listAudioCaptureDevices()
        : Future<List<LinuxAudioCaptureDevice>>.value(const []);
    LinuxV4l2VideoMode? selectedVideoMode;
    LinuxAudioCaptureDevice? selectedAudioCaptureDevice;
    var previewAudio = false;
    var enableTimeshift = false;
    final frequencyController = TextEditingController();
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            backgroundColor: RpColors.gray_900,
            title: Text(
              LocaleKeys.linuxDeviceSettings.tr,
              style: const TextStyle(color: RpColors.white),
            ),
            content: SizedBox(
              width: 520,
              height: 420,
              child: FutureBuilder<List<LinuxV4l2Control>>(
                future: controls,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        LocaleKeys.linuxDeviceControlsUnavailable.trParams({
                          'error': snapshot.error.toString(),
                        }),
                        style: const TextStyle(color: RpColors.white_300),
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final adjustableControls = snapshot.data!
                      .where(
                        (control) =>
                            control.isAdjustableInteger ||
                            control.isBooleanSwitch ||
                            control.isSelectableMenu,
                      )
                      .toList();
                  return ListView(
                    children: [
                      Text(
                        '${device.name} (${device.path})\n'
                        '${LocaleKeys.linuxDeviceDriver.trParams({'driver': device.driver})}',
                        style: const TextStyle(color: RpColors.white_300),
                      ),
                      const SizedBox(height: 12),
                      FutureBuilder<List<LinuxV4l2VideoMode>>(
                        future: videoModes,
                        builder: (context, modeSnapshot) {
                          if (modeSnapshot.hasError) {
                            return Text(
                              LocaleKeys.linuxVideoFormatsUnavailable.trParams({
                                'error': modeSnapshot.error.toString(),
                              }),
                              style: const TextStyle(color: RpColors.white_300),
                            );
                          }
                          if (!modeSnapshot.hasData) {
                            return const LinearProgressIndicator();
                          }
                          final modes = modeSnapshot.data!;
                          if (modes.isEmpty) {
                            return Text(
                              LocaleKeys.linuxNoVideoFormats.tr,
                              style: const TextStyle(color: RpColors.white_300),
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                LocaleKeys.linuxVideoFormats.tr,
                                style: const TextStyle(color: RpColors.white),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: DropdownButton<LinuxV4l2VideoMode>(
                                      isExpanded: true,
                                      value: selectedVideoMode,
                                      hint: Text(
                                        LocaleKeys.linuxSelectVideoFormat.tr,
                                      ),
                                      items: modes
                                          .map(
                                            (mode) =>
                                                DropdownMenuItem<
                                                  LinuxV4l2VideoMode
                                                >(
                                                  value: mode,
                                                  child: Text(
                                                    mode.label,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                          )
                                          .toList(),
                                      onChanged: (mode) => setState(
                                        () => selectedVideoMode = mode,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: selectedVideoMode == null
                                        ? null
                                        : () async {
                                            try {
                                              await LinuxVideoDevice.setVideoMode(
                                                devicePath: device.path,
                                                mode: selectedVideoMode!,
                                              );
                                              RpSnackbar.success(
                                                message: LocaleKeys
                                                    .linuxVideoFormatApplied
                                                    .trParams({
                                                      'mode': selectedVideoMode!
                                                          .label,
                                                    }),
                                              );
                                            } catch (error) {
                                              RpSnackbar.error(
                                                message: LocaleKeys
                                                    .linuxVideoFormatSetFailed
                                                    .trParams({
                                                      'error': error.toString(),
                                                    }),
                                              );
                                            }
                                          },
                                    child: Text(
                                      LocaleKeys.linuxApplyVideoFormat.tr,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          LocaleKeys.linuxEnableV4l2Timeshift.tr,
                          style: const TextStyle(color: RpColors.white),
                        ),
                        value: enableTimeshift,
                        onChanged: (enabled) {
                          setState(() {
                            enableTimeshift = enabled;
                            if (enabled &&
                                backend != PlaybackBackendKind.gstreamer) {
                              audioCaptureDevices =
                                  NativePlaybackBackendController.to
                                      .listAudioCaptureDevices();
                            } else if (!enabled &&
                                backend != PlaybackBackendKind.gstreamer) {
                              previewAudio = false;
                              selectedAudioCaptureDevice = null;
                            }
                          });
                        },
                      ),
                      if (backend != PlaybackBackendKind.gstreamer &&
                          !enableTimeshift)
                        Text(
                          LocaleKeys.linuxAudioCaptureRequiresGStreamer.tr,
                          style: const TextStyle(color: RpColors.white_300),
                        )
                      else
                        FutureBuilder<List<LinuxAudioCaptureDevice>>(
                          future: audioCaptureDevices,
                          builder: (context, audioSnapshot) {
                            if (audioSnapshot.hasError) {
                              return Text(
                                LocaleKeys.linuxAudioCaptureUnavailable
                                    .trParams({
                                      'error': audioSnapshot.error.toString(),
                                    }),
                                style: const TextStyle(
                                  color: RpColors.white_300,
                                ),
                              );
                            }
                            if (!audioSnapshot.hasData) {
                              return const LinearProgressIndicator();
                            }
                            final audioDevices = audioSnapshot.data!;
                            if (audioDevices.isEmpty) {
                              return Text(
                                LocaleKeys.linuxNoAudioCaptureDevices.tr,
                                style: const TextStyle(
                                  color: RpColors.white_300,
                                ),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    enableTimeshift
                                        ? LocaleKeys.linuxTimeshiftAudio.tr
                                        : LocaleKeys.linuxPreviewAudio.tr,
                                    style: const TextStyle(
                                      color: RpColors.white,
                                    ),
                                  ),
                                  value: previewAudio,
                                  onChanged: (enabled) => setState(() {
                                    previewAudio = enabled;
                                    if (enabled &&
                                        selectedAudioCaptureDevice == null) {
                                      selectedAudioCaptureDevice =
                                          audioDevices.first;
                                    }
                                  }),
                                ),
                                if (previewAudio)
                                  DropdownButtonFormField<String>(
                                    initialValue:
                                        audioDevices.any(
                                          (candidate) =>
                                              candidate.id ==
                                              selectedAudioCaptureDevice?.id,
                                        )
                                        ? selectedAudioCaptureDevice!.id
                                        : null,
                                    decoration: InputDecoration(
                                      labelText:
                                          LocaleKeys.linuxAudioCaptureSource.tr,
                                    ),
                                    items: audioDevices
                                        .map(
                                          (audioDevice) =>
                                              DropdownMenuItem<String>(
                                                value: audioDevice.id,
                                                child: Text(
                                                  audioDevice.name,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                        )
                                        .toList(),
                                    onChanged: (deviceId) => setState(() {
                                      selectedAudioCaptureDevice = audioDevices
                                          .firstWhere(
                                            (candidate) =>
                                                candidate.id == deviceId,
                                          );
                                    }),
                                  ),
                              ],
                            );
                          },
                        ),
                      if (analogTuner) ...[
                        TextField(
                          controller: frequencyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: LocaleKeys.linuxTunerFrequency.tr,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              final frequency = double.tryParse(
                                frequencyController.text.trim(),
                              );
                              if (frequency == null) {
                                RpSnackbar.error(
                                  message: LocaleKeys.linuxControlSetFailed
                                      .trParams({
                                        'control':
                                            LocaleKeys.linuxTunerFrequency.tr,
                                        'error': 'Invalid frequency.',
                                      }),
                                );
                                return;
                              }
                              try {
                                await LinuxVideoDevice.setTunerFrequency(
                                  devicePath: device.path,
                                  frequencyMhz: frequency,
                                );
                              } catch (error) {
                                RpSnackbar.error(
                                  message: LocaleKeys.linuxControlSetFailed
                                      .trParams({
                                        'control':
                                            LocaleKeys.linuxTunerFrequency.tr,
                                        'error': error.toString(),
                                      }),
                                );
                              }
                            },
                            child: Text(LocaleKeys.linuxSetTunerFrequency.tr),
                          ),
                        ),
                      ],
                      if (adjustableControls.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            LocaleKeys.linuxNoAdjustableControls.tr,
                            style: const TextStyle(color: RpColors.white_300),
                          ),
                        ),
                      for (final control in adjustableControls)
                        _V4l2ControlTile(
                          control: control,
                          onChanged: (value) async {
                            final steppedValue =
                                control.minimum +
                                ((value - control.minimum) / control.step)
                                        .round() *
                                    control.step;
                            try {
                              await LinuxVideoDevice.setControl(
                                devicePath: device.path,
                                control: control,
                                value: steppedValue,
                              );
                              setState(() {
                                controls = LinuxVideoDevice.readControls(
                                  device.path,
                                );
                              });
                            } catch (error) {
                              RpSnackbar.error(
                                message: LocaleKeys.linuxControlSetFailed
                                    .trParams({
                                      'control': control.name,
                                      'error': error.toString(),
                                    }),
                              );
                            }
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(LocaleKeys.close.tr),
              ),
            ],
          ),
        ),
      );
      return _LinuxDeviceSettingsSelection(
        enableTimeshift: enableTimeshift,
        audioCaptureDevice: previewAudio ? selectedAudioCaptureDevice : null,
      );
    } finally {
      frequencyController.dispose();
    }
  }

  static Future<void> showOpticalDisc(
    BuildContext context, {
    required bool bluRay,
  }) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    late final List<String> devices;
    try {
      devices = await _listDevicePaths(RegExp(r'^(?:sr\d+|cdrom|dvd)$'));
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.linuxMediaInputFailed.trParams({
          'error': error.toString(),
        }),
      );
      return;
    }
    if (!context.mounted) return;
    var selectedPath = devices.isEmpty ? null : devices.first;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            bluRay ? LocaleKeys.menuOpenBluRay.tr : LocaleKeys.menuOpenDvd.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 400,
            child: devices.isEmpty
                ? Text(
                    LocaleKeys.linuxNoOpticalDevices.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioGroup<String>(
                        groupValue: selectedPath,
                        onChanged: (value) =>
                            setState(() => selectedPath = value),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: devices
                              .map(
                                (devicePath) => RadioListTile<String>(
                                  value: devicePath,
                                  title: Text(
                                    devicePath,
                                    style: const TextStyle(
                                      color: RpColors.white,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.cancel.tr),
            ),
            ElevatedButton(
              onPressed: selectedPath == null
                  ? null
                  : () async {
                      try {
                        await ControlsController.to.openLinuxOpticalDisc(
                          devicePath: selectedPath!,
                          bluRay: bluRay,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxMediaInputFailed.trParams({
                            'error': error.toString(),
                          }),
                        );
                      }
                    },
              child: Text(LocaleKeys.navigatorOpen.tr),
            ),
          ],
        ),
      ),
    );
  }

  static Future<List<String>> _listDevicePaths(RegExp deviceNamePattern) async {
    final devicePaths = <String>{};
    await for (final entity in Directory('/dev').list(followLinks: false)) {
      if (!deviceNamePattern.hasMatch(p.basename(entity.path)) ||
          FileSystemEntity.typeSync(entity.path, followLinks: true) ==
              FileSystemEntityType.notFound) {
        continue;
      }
      devicePaths.add(await entity.resolveSymbolicLinks());
    }
    return devicePaths.toList()..sort();
  }
}

class _V4l2ControlTile extends StatefulWidget {
  const _V4l2ControlTile({required this.control, required this.onChanged});

  final LinuxV4l2Control control;
  final ValueChanged<int> onChanged;

  @override
  State<_V4l2ControlTile> createState() => _V4l2ControlTileState();
}

class _V4l2ControlTileState extends State<_V4l2ControlTile> {
  late double value = widget.control.value.toDouble();

  @override
  Widget build(BuildContext context) {
    final control = widget.control;
    if (control.isBooleanSwitch) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          control.name,
          style: const TextStyle(color: RpColors.white),
        ),
        value: value != 0,
        onChanged: (enabled) {
          final nextValue = enabled ? 1 : 0;
          setState(() => value = nextValue.toDouble());
          widget.onChanged(nextValue);
        },
      );
    }
    if (control.isSelectableMenu) {
      return Row(
        children: [
          Expanded(
            child: Text(
              control.name,
              style: const TextStyle(color: RpColors.white),
            ),
          ),
          DropdownButton<int>(
            value: control.menuOptions.any((option) => option.value == value)
                ? value.round()
                : null,
            items: control.menuOptions
                .map(
                  (option) => DropdownMenuItem<int>(
                    value: option.value,
                    child: Text(option.label),
                  ),
                )
                .toList(),
            onChanged: (nextValue) {
              if (nextValue == null) return;
              setState(() => value = nextValue.toDouble());
              widget.onChanged(nextValue);
            },
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${control.name}: ${value.round()}',
          style: const TextStyle(color: RpColors.white),
        ),
        Slider(
          value: value
              .clamp(control.minimum.toDouble(), control.maximum.toDouble())
              .toDouble(),
          min: control.minimum.toDouble(),
          max: control.maximum.toDouble(),
          divisions: (control.maximum - control.minimum) ~/ control.step,
          onChanged: (nextValue) => setState(() => value = nextValue),
          onChangeEnd: (nextValue) => widget.onChanged(nextValue.round()),
        ),
      ],
    );
  }
}
