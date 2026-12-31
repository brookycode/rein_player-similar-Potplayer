import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/frame_size_controller.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class FrameSizePresetManagerDialog extends StatefulWidget {
  const FrameSizePresetManagerDialog({super.key});

  @override
  State<FrameSizePresetManagerDialog> createState() =>
      _FrameSizePresetManagerDialogState();
}

class _FrameSizePresetManagerDialogState
    extends State<FrameSizePresetManagerDialog> {
  final _controller = FrameSizeController.to;
  String _selectedId = FrameSizePreset.defaultId;

  FrameSizePreset? get _selectedPreset {
    for (final preset in _controller.allPresets) {
      if (preset.id == _selectedId) return preset;
    }
    return null;
  }

  Future<void> _addPreset() async {
    final name = await _editNameDialog();
    if (name == null) return;
    if (await _controller.saveCurrentAsPreset(name)) {
      setState(() => _selectedId = _controller.presets.last.id);
    }
  }

  Future<void> _renamePreset(FrameSizePreset preset) async {
    final name = await _editNameDialog(initialName: preset.name);
    if (name == null) return;
    await _controller.renamePreset(preset, name);
  }

  Future<String?> _editNameDialog({String initialName = ''}) async {
    final textController = TextEditingController(text: initialName);
    final result = await Get.dialog<String>(
      AlertDialog(
        title: Text(
          initialName.isEmpty
              ? LocaleKeys.frameSizePresetAdd.tr
              : LocaleKeys.frameSizePresetRename.tr,
        ),
        content: TextField(
          controller: textController,
          autofocus: true,
          maxLength: FrameSizePreset.maxNameLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: LocaleKeys.frameSizePresetName.tr,
          ),
          onSubmitted: (value) => Get.back(result: value),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: textController.text),
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      ),
    );
    textController.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.frameSizePresetManager.tr),
        content: SizedBox(
          width: 440,
          height: 420,
          child: Obx(() {
            final presets = _controller.allPresets;
            if (!presets.any((preset) => preset.id == _selectedId)) {
              _selectedId = FrameSizePreset.defaultId;
            }
            final selectedPreset = _selectedPreset;
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: presets.length,
                    itemBuilder: (context, index) {
                      final preset = presets[index];
                      final selected = preset.id == _selectedId;
                      return ListTile(
                        selected: selected,
                        leading: Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                        ),
                        title: Text(_localizedPresetName(preset)),
                        subtitle: Text(
                          'X ${preset.transform.scaleX.toStringAsFixed(2)}  '
                          'Y ${preset.transform.scaleY.toStringAsFixed(2)}  '
                          'Pos X ${preset.transform.positionX.toStringAsFixed(2)}  '
                          'Pos Y ${preset.transform.positionY.toStringAsFixed(2)}',
                        ),
                        onTap: () => setState(() => _selectedId = preset.id),
                      );
                    },
                  ),
                ),
                const Divider(),
                Wrap(
                  spacing: 6,
                  children: [
                    IconButton(
                      tooltip: LocaleKeys.frameSizePresetAdd.tr,
                      onPressed: _addPreset,
                      icon: const Icon(Icons.add),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.frameSizePresetRename.tr,
                      onPressed:
                          selectedPreset != null && !selectedPreset.isBuiltIn
                              ? () => _renamePreset(selectedPreset)
                              : null,
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.frameSizePresetUpdate.tr,
                      onPressed:
                          selectedPreset != null && !selectedPreset.isBuiltIn
                              ? () => _controller
                                  .updatePresetFromCurrent(selectedPreset)
                              : null,
                      icon: const Icon(Icons.save),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.frameSizePresetMoveUp.tr,
                      onPressed: _canMoveSelected(-1)
                          ? () => _controller.movePreset(selectedPreset!, -1)
                          : null,
                      icon: const Icon(Icons.arrow_upward),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.frameSizePresetMoveDown.tr,
                      onPressed: _canMoveSelected(1)
                          ? () => _controller.movePreset(selectedPreset!, 1)
                          : null,
                      icon: const Icon(Icons.arrow_downward),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.delete.tr,
                      onPressed:
                          selectedPreset != null && !selectedPreset.isBuiltIn
                              ? () => _controller.deletePreset(selectedPreset)
                              : null,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: () {
              final preset = _selectedPreset;
              if (preset == null) return;
              _controller.applyPreset(preset);
              Get.back();
            },
            child: Text(LocaleKeys.frameSizePresetApply.tr),
          ),
        ],
      );

  bool _canMoveSelected(int offset) {
    final selected = _selectedPreset;
    if (selected == null || selected.isBuiltIn) return false;
    final index = _controller.presets.indexWhere(
      (preset) => preset.id == selected.id,
    );
    final destination = index + offset;
    return destination >= 0 && destination < _controller.presets.length;
  }

  String _localizedPresetName(FrameSizePreset preset) => switch (preset.id) {
        'builtin:default' => LocaleKeys.frameSizePresetDefault.tr,
        'builtin:zoom-1' => LocaleKeys.frameSizePresetZoom1.tr,
        'builtin:zoom-2' => LocaleKeys.frameSizePresetZoom2.tr,
        'builtin:zoom-3' => LocaleKeys.frameSizePresetZoom3.tr,
        'builtin:width-1' => LocaleKeys.frameSizePresetWidth1.tr,
        'builtin:width-2' => LocaleKeys.frameSizePresetWidth2.tr,
        'builtin:width-3' => LocaleKeys.frameSizePresetWidth3.tr,
        'builtin:height-1' => LocaleKeys.frameSizePresetHeight1.tr,
        'builtin:height-2' => LocaleKeys.frameSizePresetHeight2.tr,
        'builtin:height-3' => LocaleKeys.frameSizePresetHeight3.tr,
        _ => preset.name,
      };
}
