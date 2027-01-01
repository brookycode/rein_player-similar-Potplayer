import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/player_frame/controller/window_size_controller.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class CustomWindowSizeDialog extends StatefulWidget {
  const CustomWindowSizeDialog({super.key});

  @override
  State<CustomWindowSizeDialog> createState() => _CustomWindowSizeDialogState();
}

class _CustomWindowSizeDialogState extends State<CustomWindowSizeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _widthController = TextEditingController(text: '800');
  final _heightController = TextEditingController(text: '600');

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (!_formKey.currentState!.validate()) return;
    final resized = await WindowSizeController.to.resizeToCustomSize(
      Size(
        double.parse(_widthController.text),
        double.parse(_heightController.text),
      ),
    );
    if (resized) Get.back();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.menuWindowSizeCustom.tr),
        content: SizedBox(
          width: 320,
          child: Form(
            key: _formKey,
            child: Row(
              children: [
                Expanded(
                  child: _dimensionField(
                    _widthController,
                    LocaleKeys.windowSizeWidth.tr,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('×'),
                ),
                Expanded(
                  child: _dimensionField(
                    _heightController,
                    LocaleKeys.windowSizeHeight.tr,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: _apply,
            child: Text(LocaleKeys.windowSizeApply.tr),
          ),
        ],
      );

  Widget _dimensionField(TextEditingController controller, String label) =>
      TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final dimension = int.tryParse(value ?? '');
          if (dimension == null ||
              dimension < WindowSizeController.minCustomDimension ||
              dimension > WindowSizeController.maxCustomDimension) {
            return LocaleKeys.windowSizeInvalid.tr;
          }
          return null;
        },
      );
}
