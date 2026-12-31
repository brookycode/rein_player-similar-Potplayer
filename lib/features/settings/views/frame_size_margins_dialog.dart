import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/frame_size_controller.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class FrameSizeMarginsDialog extends StatefulWidget {
  const FrameSizeMarginsDialog({
    required this.margins,
    super.key,
  });

  final FrameSizeMargins margins;

  @override
  State<FrameSizeMarginsDialog> createState() => _FrameSizeMarginsDialogState();
}

class _FrameSizeMarginsDialogState extends State<FrameSizeMarginsDialog> {
  late final _controllers = <String, TextEditingController>{
    'top': TextEditingController(text: widget.margins.top.toString()),
    'left': TextEditingController(text: widget.margins.left.toString()),
    'right': TextEditingController(text: widget.margins.right.toString()),
    'bottom': TextEditingController(text: widget.margins.bottom.toString()),
  };
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nextMargins = FrameSizeMargins(
      top: double.parse(_controllers['top']!.text),
      left: double.parse(_controllers['left']!.text),
      right: double.parse(_controllers['right']!.text),
      bottom: double.parse(_controllers['bottom']!.text),
    );
    if (await FrameSizeController.to.updateMargins(nextMargins)) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.frameSizeMarginsTitle.tr),
        content: SizedBox(
          width: 360,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final side in ['top', 'left', 'right', 'bottom'])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: TextFormField(
                      controller: _controllers[side],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: _sideLabel(side),
                        suffixText: '%',
                      ),
                      validator: (value) {
                        final margin = double.tryParse(value ?? '');
                        if (margin == null ||
                            !margin.isFinite ||
                            margin < 0 ||
                            margin > FrameSizeMargins.maxMarginPercent) {
                          return LocaleKeys.frameSizeMarginsInvalid.tr;
                        }
                        return null;
                      },
                    ),
                  ),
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

  String _sideLabel(String side) => switch (side) {
        'top' => LocaleKeys.frameSizeMarginTop.tr,
        'left' => LocaleKeys.frameSizeMarginLeft.tr,
        'right' => LocaleKeys.frameSizeMarginRight.tr,
        _ => LocaleKeys.frameSizeMarginBottom.tr,
      };
}
