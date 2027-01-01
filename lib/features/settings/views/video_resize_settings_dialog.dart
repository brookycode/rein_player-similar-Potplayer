import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

typedef VideoResizeTargetValues = ({int width, int height});

class VideoResizeSettingsDialog extends StatefulWidget {
  const VideoResizeSettingsDialog({
    required this.width,
    required this.height,
    super.key,
  });

  final int width;
  final int height;

  @override
  State<VideoResizeSettingsDialog> createState() =>
      _VideoResizeSettingsDialogState();
}

class _VideoResizeSettingsDialogState extends State<VideoResizeSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _widthController = TextEditingController(text: '${widget.width}');
  late final _heightController = TextEditingController(
    text: '${widget.height}',
  );

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  String? _validateDimension(String? text) {
    final value = int.tryParse(text ?? '');
    if (value == null ||
        value < Settings.minVideoResizeDimension ||
        value > Settings.maxVideoResizeDimension) {
      return LocaleKeys.menuVideoResizeDimensionsInvalid.tr;
    }
    return null;
  }

  Widget _dimensionField(String label, TextEditingController controller) =>
      SizedBox(
        width: 140,
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: label),
          validator: _validateDimension,
        ),
      );

  void _save() {
    if (_formKey.currentState?.validate() != true) return;
    Get.back<VideoResizeTargetValues>(
      result: (
        width: int.parse(_widthController.text),
        height: int.parse(_heightController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(LocaleKeys.menuVideoResizeSettingsTitle.tr),
    content: Form(
      key: _formKey,
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          _dimensionField(LocaleKeys.menuVideoResizeWidth.tr, _widthController),
          _dimensionField(
            LocaleKeys.menuVideoResizeHeight.tr,
            _heightController,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Get.back(),
        child: Text(LocaleKeys.cancel.tr),
      ),
      FilledButton(onPressed: _save, child: Text(LocaleKeys.save.tr)),
    ],
  );
}
