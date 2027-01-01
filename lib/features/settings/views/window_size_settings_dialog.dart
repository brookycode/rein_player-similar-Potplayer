import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/player_frame/controller/window_size_controller.dart';
import 'package:rein_player/features/settings/models/window_size_configuration.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class WindowSizeSettingsDialog extends StatefulWidget {
  const WindowSizeSettingsDialog({super.key});

  @override
  State<WindowSizeSettingsDialog> createState() =>
      _WindowSizeSettingsDialogState();
}

class _WindowSizeSettingsDialogState extends State<WindowSizeSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controllers = [
    for (final value
        in WindowSizeController.to.configuration.value.desktopSizePercentages)
      TextEditingController(text: value.toString()),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final percentages = _controllers
        .map((controller) => int.parse(controller.text))
        .toList(growable: false);
    final saved = await WindowSizeController.to.updateConfiguration(
      WindowSizeConfiguration(desktopSizePercentages: percentages),
    );
    if (saved) Get.back();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.menuWindowSizeControl.tr),
        content: SizedBox(
          width: 360,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(LocaleKeys.windowSizeControlDescription.tr),
                const SizedBox(height: 16),
                for (var index = 0; index < _controllers.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            LocaleKeys.windowSizePresetSlot.trParams({
                              'number': '${index + 1}',
                            }),
                          ),
                        ),
                        SizedBox(
                          width: 90,
                          child: TextFormField(
                            controller: _controllers[index],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              suffixText: '%',
                              isDense: true,
                            ),
                            validator: (value) {
                              final percent = int.tryParse(value ?? '');
                              if (percent == null ||
                                  percent <
                                      WindowSizeConfiguration
                                          .minDesktopSizePercent ||
                                  percent >
                                      WindowSizeConfiguration
                                          .maxDesktopSizePercent) {
                                return LocaleKeys.windowSizeInvalid.tr;
                              }
                              return null;
                            },
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(
                            () => _controllers[index].text =
                                WindowSizeConfiguration
                                    .defaultDesktopSizePercentages[index]
                                    .toString(),
                          ),
                          child: Text(LocaleKeys.windowSizeReset.tr),
                        ),
                      ],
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
            onPressed: _save,
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      );
}
