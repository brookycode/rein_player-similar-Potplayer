import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/video_frame_sequence_filename.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class VideoFrameSequenceSettingsDialog extends StatefulWidget {
  const VideoFrameSequenceSettingsDialog({super.key});

  @override
  State<VideoFrameSequenceSettingsDialog> createState() =>
      _VideoFrameSequenceSettingsDialogState();
}

class _VideoFrameSequenceSettingsDialogState
    extends State<VideoFrameSequenceSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _countController = TextEditingController(
    text: '${SettingsController.to.settings.videoFrameSequenceCount}',
  );
  late final _intervalController = TextEditingController(
    text: '${SettingsController.to.settings.videoFrameSequenceIntervalMs}',
  );
  late final _frameIntervalController = TextEditingController(
    text: '${SettingsController.to.settings.videoFrameSequenceIntervalFrames}',
  );
  late final _filenameTemplateController = TextEditingController(
    text: SettingsController.to.settings.videoFrameSequenceFilenameTemplate,
  );
  late VideoFrameSequenceIntervalMode _intervalMode =
      SettingsController.to.settings.videoFrameSequenceIntervalMode;

  @override
  void dispose() {
    _countController.dispose();
    _intervalController.dispose();
    _frameIntervalController.dispose();
    _filenameTemplateController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;
    try {
      await SettingsController.to.updateVideoFrameSequenceSettings(
        count: int.parse(_countController.text.trim()),
        intervalMs:
            int.tryParse(_intervalController.text.trim()) ??
            SettingsController.to.settings.videoFrameSequenceIntervalMs,
        intervalMode: _intervalMode,
        intervalFrames:
            int.tryParse(_frameIntervalController.text.trim()) ??
            SettingsController.to.settings.videoFrameSequenceIntervalFrames,
        filenameTemplate: _filenameTemplateController.text,
      );
      RpSnackbar.success(
        message: LocaleKeys.videoFrameSequenceSettingsSaved.tr,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoFrameSequenceSettingsFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  String? _validateInteger(
    String? value, {
    required int min,
    required int max,
    required String errorKey,
  }) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < min || number > max) {
      return errorKey.tr;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: RpColors.gray_900,
    title: Text(
      LocaleKeys.videoFrameSequenceSettingsTitle.tr,
      style: const TextStyle(color: RpColors.white),
    ),
    content: Form(
      key: _formKey,
      child: SizedBox(
        width: 460,
        height: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _countController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoFrameSequenceCount.tr,
                ),
                validator: (value) => _validateInteger(
                  value,
                  min: Settings.minVideoFrameSequenceCount,
                  max: Settings.maxVideoFrameSequenceCount,
                  errorKey: LocaleKeys.videoFrameSequenceCountValidation,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<VideoFrameSequenceIntervalMode>(
                initialValue: _intervalMode,
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoFrameSequenceIntervalMode.tr,
                ),
                items: [
                  DropdownMenuItem(
                    value: VideoFrameSequenceIntervalMode.milliseconds,
                    child: Text(
                      LocaleKeys.videoFrameSequenceIntervalMilliseconds.tr,
                    ),
                  ),
                  DropdownMenuItem(
                    value: VideoFrameSequenceIntervalMode.frames,
                    child: Text(LocaleKeys.videoFrameSequenceIntervalFrames.tr),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _intervalMode = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: ValueKey(_intervalMode),
                controller:
                    _intervalMode == VideoFrameSequenceIntervalMode.frames
                    ? _frameIntervalController
                    : _intervalController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText:
                      _intervalMode == VideoFrameSequenceIntervalMode.frames
                      ? LocaleKeys.videoFrameSequenceIntervalFrames.tr
                      : LocaleKeys.videoFrameSequenceInterval.tr,
                  suffixText:
                      _intervalMode == VideoFrameSequenceIntervalMode.frames
                      ? 'frames'
                      : 'ms',
                ),
                validator: (value) => _validateInteger(
                  value,
                  min: _intervalMode == VideoFrameSequenceIntervalMode.frames
                      ? Settings.minVideoFrameSequenceIntervalFrames
                      : Settings.minVideoFrameSequenceIntervalMs,
                  max: _intervalMode == VideoFrameSequenceIntervalMode.frames
                      ? Settings.maxVideoFrameSequenceIntervalFrames
                      : Settings.maxVideoFrameSequenceIntervalMs,
                  errorKey:
                      _intervalMode == VideoFrameSequenceIntervalMode.frames
                      ? LocaleKeys.videoFrameSequenceFrameIntervalValidation
                      : LocaleKeys.videoFrameSequenceIntervalValidation,
                ),
              ),
              if (_intervalMode == VideoFrameSequenceIntervalMode.frames)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    LocaleKeys.videoFrameSequenceFrameModeMpvOnly.tr,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _filenameTemplateController,
                maxLength: maxVideoFrameSequenceFilenameTemplateLength,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoFrameSequenceFilenameTemplate.tr,
                  helperText:
                      LocaleKeys.videoFrameSequenceFilenameTemplateHelp.tr,
                ),
                validator: (value) =>
                    videoFrameSequenceFilenameTemplateError(value ?? '') == null
                    ? null
                    : LocaleKeys
                          .videoFrameSequenceFilenameTemplateValidation
                          .tr,
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: Get.back, child: Text(LocaleKeys.cancel.tr)),
      ElevatedButton(onPressed: _save, child: Text(LocaleKeys.save.tr)),
    ],
  );
}
