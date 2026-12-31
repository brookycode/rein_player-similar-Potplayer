import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/aspect_ratio_controller.dart';
import 'package:rein_player/features/settings/models/aspect_ratio_configuration.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class AspectRatioSettingsDialog extends StatefulWidget {
  const AspectRatioSettingsDialog({
    required this.configuration,
    super.key,
  });

  final AspectRatioConfiguration configuration;

  @override
  State<AspectRatioSettingsDialog> createState() =>
      _AspectRatioSettingsDialogState();
}

class _AspectRatioSettingsDialogState extends State<AspectRatioSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late AspectRatioMode _mode = widget.configuration.mode;
  late AspectRatioOverride _override = widget.configuration.aspectRatioOverride;
  late final _widthController = TextEditingController(
    text: widget.configuration.customWidth.toString(),
  );
  late final _heightController = TextEditingController(
    text: widget.configuration.customHeight.toString(),
  );

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (await AspectRatioController.to.updateConfiguration(
      widget.configuration.copyWith(
        mode: _mode,
        aspectRatioOverride: _override,
        customWidth: int.parse(_widthController.text),
        customHeight: int.parse(_heightController.text),
      ),
    )) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.aspectRatioSettings.tr),
        content: SizedBox(
          width: 380,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<AspectRatioMode>(
                  initialValue: _mode,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.aspectRatioMode.tr,
                  ),
                  items: [
                    for (final mode in AspectRatioMode.values)
                      DropdownMenuItem(
                        value: mode,
                        child: Text(_modeName(mode)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _mode = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<AspectRatioOverride>(
                  initialValue: _override,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.aspectRatioOverride.tr,
                  ),
                  items: [
                    for (final override in AspectRatioOverride.values)
                      DropdownMenuItem(
                        value: override,
                        child: Text(_overrideName(override)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _override = value);
                  },
                ),
                if (_override == AspectRatioOverride.custom) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ratioField(
                          _widthController,
                          LocaleKeys.aspectRatioWidth.tr,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(':'),
                      ),
                      Expanded(
                        child: _ratioField(
                          _heightController,
                          LocaleKeys.aspectRatioHeight.tr,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: _save,
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      );

  Widget _ratioField(TextEditingController controller, String label) =>
      TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final dimension = int.tryParse(value ?? '');
          if (dimension == null ||
              dimension < AspectRatioConfiguration.minCustomRatioDimension ||
              dimension > AspectRatioConfiguration.maxCustomRatioDimension) {
            return LocaleKeys.aspectRatioInvalid.tr;
          }
          return null;
        },
      );

  String _modeName(AspectRatioMode mode) => switch (mode) {
        AspectRatioMode.keepAspectRatio => LocaleKeys.aspectRatioKeepAspect.tr,
        AspectRatioMode.stretchKeepingAspectRatio =>
          LocaleKeys.aspectRatioStretchKeepAspect.tr,
        AspectRatioMode.stretch => LocaleKeys.aspectRatioStretch.tr,
        AspectRatioMode.halfOutputSize =>
          LocaleKeys.aspectRatioHalfOutputSize.tr,
        AspectRatioMode.outputSize => LocaleKeys.aspectRatioOutputSize.tr,
        AspectRatioMode.oneAndHalfOutputSize =>
          LocaleKeys.aspectRatioOneAndHalfOutputSize.tr,
        AspectRatioMode.doubleOutputSize =>
          LocaleKeys.aspectRatioDoubleOutputSize.tr,
      };

  String _overrideName(AspectRatioOverride override) => switch (override) {
        AspectRatioOverride.display => LocaleKeys.aspectRatioDisplay.tr,
        AspectRatioOverride.original => LocaleKeys.aspectRatioOriginal.tr,
        AspectRatioOverride.ratio4x3 => '4:3',
        AspectRatioOverride.ratio16x9 => '16:9',
        AspectRatioOverride.ratio16x10 => '16:10',
        AspectRatioOverride.ratio185x100 => '1.85:1',
        AspectRatioOverride.ratio235x100 => '2.35:1',
        AspectRatioOverride.square => '1:1',
        AspectRatioOverride.custom => LocaleKeys.aspectRatioCustom.tr,
      };
}
