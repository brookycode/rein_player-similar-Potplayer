import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class VideoThumbnailSettingsDialog extends StatefulWidget {
  const VideoThumbnailSettingsDialog({super.key});

  @override
  State<VideoThumbnailSettingsDialog> createState() =>
      _VideoThumbnailSettingsDialogState();
}

class _VideoThumbnailSettingsDialogState
    extends State<VideoThumbnailSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _widthController = TextEditingController(
    text: '${SettingsController.to.settings.videoThumbnailSheetWidth}',
  );
  late final _columnsController = TextEditingController(
    text: '${SettingsController.to.settings.videoThumbnailSheetColumns}',
  );
  late final _marginController = TextEditingController(
    text: '${SettingsController.to.settings.videoThumbnailSheetMargin}',
  );
  late final _fontSizeController = TextEditingController(
    text: '${SettingsController.to.settings.videoThumbnailSheetLabelFontSize}',
  );
  late bool _showTimestamps =
      SettingsController.to.settings.videoThumbnailSheetShowTimestamps;
  late bool _showMediaName =
      SettingsController.to.settings.videoThumbnailSheetShowMediaName;
  late bool _boldLabels =
      SettingsController.to.settings.videoThumbnailSheetBoldLabels;
  late bool _showPlayerMark =
      SettingsController.to.settings.videoThumbnailSheetShowPlayerMark;

  @override
  void dispose() {
    _widthController.dispose();
    _columnsController.dispose();
    _marginController.dispose();
    _fontSizeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;
    try {
      await SettingsController.to.updateVideoThumbnailSheetSettings(
        width: int.parse(_widthController.text.trim()),
        columns: int.parse(_columnsController.text.trim()),
        margin: int.parse(_marginController.text.trim()),
        showTimestamps: _showTimestamps,
        showMediaName: _showMediaName,
        labelFontSize: int.parse(_fontSizeController.text.trim()),
        boldLabels: _boldLabels,
        showPlayerMark: _showPlayerMark,
      );
      RpSnackbar.success(message: LocaleKeys.videoThumbnailSettingsSaved.tr);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoThumbnailSettingsFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  String? _validateInteger(
    String? value, {
    required int min,
    required int max,
  }) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < min || number > max) {
      return LocaleKeys.videoThumbnailSettingsValidation.tr;
    }
    return null;
  }

  String? _validateLayout(String? _) {
    final width = int.tryParse(_widthController.text.trim());
    final columns = int.tryParse(_columnsController.text.trim());
    final margin = int.tryParse(_marginController.text.trim());
    if (width == null || columns == null || margin == null) return null;
    if (width - (columns + 1) * margin < columns * 80) {
      return LocaleKeys.videoThumbnailSettingsValidation.tr;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: RpColors.gray_900,
    title: Text(
      LocaleKeys.videoThumbnailSettingsTitle.tr,
      style: const TextStyle(color: RpColors.white),
    ),
    content: Form(
      key: _formKey,
      child: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _widthController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoThumbnailSheetWidth.tr,
                ),
                validator: (value) => _validateInteger(
                  value,
                  min: Settings.minVideoThumbnailSheetWidth,
                  max: Settings.maxVideoThumbnailSheetWidth,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _columnsController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoThumbnailSheetColumns.tr,
                ),
                validator: (value) => _validateInteger(
                  value,
                  min: Settings.minVideoThumbnailSheetColumns,
                  max: Settings.maxVideoThumbnailSheetColumns,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _marginController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoThumbnailSheetMargin.tr,
                ),
                validator: (value) {
                  final fieldError = _validateInteger(
                    value,
                    min: Settings.minVideoThumbnailSheetMargin,
                    max: Settings.maxVideoThumbnailSheetMargin,
                  );
                  return fieldError ?? _validateLayout(value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fontSizeController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoThumbnailSheetLabelFontSize.tr,
                ),
                validator: (value) => _validateInteger(
                  value,
                  min: Settings.minVideoThumbnailSheetFontSize,
                  max: Settings.maxVideoThumbnailSheetFontSize,
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _showTimestamps,
                title: Text(
                  LocaleKeys.videoThumbnailSheetShowTimestamps.tr,
                  style: const TextStyle(color: RpColors.white),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _showTimestamps = value);
                  }
                },
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _showMediaName,
                title: Text(
                  LocaleKeys.videoThumbnailSheetShowMediaName.tr,
                  style: const TextStyle(color: RpColors.white),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _showMediaName = value);
                  }
                },
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _boldLabels,
                title: Text(
                  LocaleKeys.videoThumbnailSheetBoldLabels.tr,
                  style: const TextStyle(color: RpColors.white),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _boldLabels = value);
                  }
                },
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _showPlayerMark,
                title: Text(
                  LocaleKeys.videoThumbnailSheetShowPlayerMark.tr,
                  style: const TextStyle(color: RpColors.white),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _showPlayerMark = value);
                  }
                },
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
