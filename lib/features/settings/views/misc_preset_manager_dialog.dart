import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/misc_preset_controller.dart';
import 'package:rein_player/features/settings/models/misc_preset.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _PresetAction {
  duplicate,
  moveUp,
  moveDown,
  rename,
  delete,
  update,
  automaticRule,
}

class MiscPresetManagerDialog extends StatefulWidget {
  const MiscPresetManagerDialog({super.key});

  @override
  State<MiscPresetManagerDialog> createState() =>
      _MiscPresetManagerDialogState();
}

class _MiscPresetManagerDialogState extends State<MiscPresetManagerDialog> {
  final _controller = MiscPresetController.to;
  String? _selectedPresetId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (_controller.presets.isNotEmpty) {
      _selectedPresetId = _controller.presets.first.id;
    }
  }

  MiscPreset? get _selectedPreset {
    final id = _selectedPresetId;
    if (id == null) return null;
    for (final preset in _controller.presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on Exception catch (error) {
      _showOperationError(error);
    } on StateError catch (error) {
      _showOperationError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showOperationError(Object error) {
    RpSnackbar.error(
      message: LocaleKeys.miscPresetOperationFailed.trParams({
        'error': error.toString(),
      }),
    );
  }

  Future<String?> _askForName({
    required String title,
    required String initialName,
  }) =>
      Get.dialog<String>(
        _PresetNameDialog(
          title: title,
          initialName: initialName,
        ),
      );

  Future<void> _addPreset() async {
    final initialName = _controller.presets.isEmpty
        ? LocaleKeys.miscPresetDefaultName.tr
        : '${LocaleKeys.miscPresetName.tr} ${_controller.presets.length + 1}';
    final name = await _askForName(
      title: LocaleKeys.miscPresetAdd.tr,
      initialName: initialName,
    );
    if (name == null || !mounted) return;
    await _run(() async {
      await _controller.addPreset(name);
      if (mounted && _controller.presets.isNotEmpty) {
        setState(() => _selectedPresetId = _controller.presets.last.id);
      }
    });
  }

  Future<void> _importPreset() async {
    await _run(() async {
      final selection = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        lockParentWindow: true,
      );
      if (selection == null) return;
      final path = selection.files.single.path;
      if (path == null) {
        throw StateError('The selected preset file has no local path.');
      }
      final file = File(path);
      if (await file.length() > MiscPresetTransfer.maxFileBytes) {
        throw const FormatException('Preset import exceeds the 1 MiB limit.');
      }
      final imported =
          await _controller.importPreset(await file.readAsString());
      if (!mounted) return;
      setState(() => _selectedPresetId = imported.id);
      RpSnackbar.success(
        message: LocaleKeys.miscPresetImportSuccess.trParams({
          'name': imported.name,
        }),
      );
    });
  }

  Future<void> _exportPreset(MiscPreset preset) async {
    await _run(() async {
      final safeName = preset.name.replaceAll(
        RegExp(r'[\\/:*?"<>|\x00-\x1F]'),
        '_',
      );
      final path = await FilePicker.platform.saveFile(
        dialogTitle: LocaleKeys.miscPresetExport.tr,
        fileName: '$safeName.rpreset.json',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (path == null) return;
      final exportPath =
          path.toLowerCase().endsWith('.json') ? path : '$path.rpreset.json';
      await File(exportPath).writeAsString(
        _controller.exportPreset(preset.id),
        flush: true,
      );
      RpSnackbar.success(
        message: LocaleKeys.miscPresetExportSuccess.trParams({
          'file': exportPath.split(Platform.pathSeparator).last,
        }),
      );
    });
  }

  Future<void> _handleAction(_PresetAction action) async {
    final preset = _selectedPreset;
    if (preset == null) return;

    switch (action) {
      case _PresetAction.duplicate:
        await _run(() async {
          await _controller.duplicatePreset(preset.id);
          if (mounted && _controller.presets.isNotEmpty) {
            setState(() => _selectedPresetId = _controller.presets.last.id);
          }
        });
      case _PresetAction.moveUp:
        await _run(() => _controller.movePreset(preset.id, -1));
      case _PresetAction.moveDown:
        await _run(() => _controller.movePreset(preset.id, 1));
      case _PresetAction.rename:
        final name = await _askForName(
          title: LocaleKeys.miscPresetRename.tr,
          initialName: preset.name,
        );
        if (name == null) return;
        await _run(() => _controller.renamePreset(preset.id, name));
      case _PresetAction.delete:
        final confirmed = await _confirm(
          title: LocaleKeys.miscPresetDelete.tr,
          message: LocaleKeys.miscPresetDeleteConfirm.trParams({
            'name': preset.name,
          }),
          confirmLabel: LocaleKeys.miscPresetDelete.tr,
        );
        if (confirmed != true) return;
        final oldIndex = _controller.presets.indexOf(preset);
        await _run(() async {
          await _controller.deletePreset(preset.id);
          if (mounted) {
            final remaining = _controller.presets;
            setState(() {
              _selectedPresetId = remaining.isEmpty
                  ? null
                  : remaining[oldIndex.clamp(0, remaining.length - 1).toInt()]
                      .id;
            });
          }
        });
      case _PresetAction.update:
        final confirmed = await _confirm(
          title: LocaleKeys.miscPresetUpdateCurrent.tr,
          message: LocaleKeys.miscPresetUpdateConfirm.tr,
          confirmLabel: LocaleKeys.save.tr,
        );
        if (confirmed != true) return;
        await _run(() => _controller.saveCurrentSettingsToPreset(preset.id));
      case _PresetAction.automaticRule:
        final rule = await Get.dialog<MiscPresetRule>(
          MiscPresetRuleDialog(initialRule: preset.autoRule),
        );
        if (rule == null) return;
        await _run(() => _controller.setAutoRule(preset.id, rule));
    }
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) =>
      Get.dialog<bool>(
        AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(LocaleKeys.cancel.tr),
            ),
            FilledButton(
              onPressed: () => Get.back(result: true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Obx(() {
        final presets = _controller.presets;
        final activePresetId = _controller.activePresetId.value;
        final selected = _selectedPreset;
        final screenSize = MediaQuery.sizeOf(context);
        final width = (screenSize.width - 80).clamp(280.0, 760.0);
        final height = (screenSize.height - 180).clamp(300.0, 620.0);
        final selectedIndex = selected == null ? -1 : presets.indexOf(selected);

        return AlertDialog(
          title: Text(LocaleKeys.miscPresetManager.tr),
          content: SizedBox(
            width: width.toDouble(),
            height: height.toDouble(),
            child: Column(
              children: [
                if (_controller.loadError.isNotEmpty)
                  _buildCorruptStorageNotice(_controller.loadError.value),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          LocaleKeys.miscPresetRestartNotice.tr,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final narrow = constraints.maxWidth < 520;
                      final list = _buildPresetList(presets, activePresetId);
                      final details = _buildSelectedDetails(selected);
                      if (narrow) {
                        return Column(
                          children: [
                            SizedBox(height: 132, child: list),
                            const Divider(height: 12),
                            Expanded(child: details),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          SizedBox(width: 220, child: list),
                          const VerticalDivider(width: 16),
                          Expanded(child: details),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _busy ||
                              _controller.loadError.isNotEmpty ||
                              presets.length >= MiscPresetController.maxPresets
                          ? null
                          : _addPreset,
                      icon: const Icon(Icons.add),
                      label: Text(LocaleKeys.miscPresetAdd.tr),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ||
                              _controller.loadError.isNotEmpty ||
                              presets.length >= MiscPresetController.maxPresets
                          ? null
                          : _importPreset,
                      icon: const Icon(Icons.file_open),
                      label: Text(LocaleKeys.miscPresetImport.tr),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ||
                              selected == null ||
                              _controller.loadError.isNotEmpty
                          ? null
                          : () => _exportPreset(selected),
                      icon: const Icon(Icons.file_download_outlined),
                      label: Text(LocaleKeys.miscPresetExport.tr),
                    ),
                    FilledButton.icon(
                      onPressed: _busy || selected == null
                          ? null
                          : () => _run(
                                () => _controller.activatePreset(selected.id),
                              ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(LocaleKeys.miscPresetActivate.tr),
                    ),
                    PopupMenuButton<_PresetAction>(
                      enabled: !_busy &&
                          selected != null &&
                          _controller.loadError.isEmpty,
                      tooltip: LocaleKeys.miscPresetManager.tr,
                      onSelected: _handleAction,
                      itemBuilder: (context) => [
                        _actionItem(
                          _PresetAction.duplicate,
                          LocaleKeys.miscPresetDuplicate,
                          Icons.copy,
                          enabled:
                              presets.length < MiscPresetController.maxPresets,
                        ),
                        _actionItem(
                          _PresetAction.moveUp,
                          LocaleKeys.miscPresetMoveUp,
                          Icons.arrow_upward,
                          enabled: selectedIndex > 0,
                        ),
                        _actionItem(
                          _PresetAction.moveDown,
                          LocaleKeys.miscPresetMoveDown,
                          Icons.arrow_downward,
                          enabled: selectedIndex >= 0 &&
                              selectedIndex < presets.length - 1,
                        ),
                        _actionItem(
                          _PresetAction.rename,
                          LocaleKeys.miscPresetRename,
                          Icons.drive_file_rename_outline,
                        ),
                        _actionItem(
                          _PresetAction.update,
                          LocaleKeys.miscPresetUpdateCurrent,
                          Icons.save,
                        ),
                        _actionItem(
                          _PresetAction.automaticRule,
                          LocaleKeys.miscPresetAutoRule,
                          Icons.filter_alt,
                        ),
                        _actionItem(
                          _PresetAction.delete,
                          LocaleKeys.miscPresetDelete,
                          Icons.delete_outline,
                        ),
                      ],
                      icon: const Icon(Icons.more_vert),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: Text(LocaleKeys.close.tr),
            ),
          ],
        );
      });

  PopupMenuItem<_PresetAction> _actionItem(
    _PresetAction action,
    String label,
    IconData icon, {
    bool enabled = true,
  }) =>
      PopupMenuItem(
        value: action,
        enabled: enabled,
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(label.tr),
          ],
        ),
      );

  Widget _buildPresetList(
    List<MiscPreset> presets,
    String activePresetId,
  ) {
    if (presets.isEmpty) {
      return Center(
        child: Text(
          LocaleKeys.miscPresetNoPresets.tr,
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.builder(
      itemCount: presets.length,
      itemBuilder: (context, index) {
        final preset = presets[index];
        final isActive = preset.id == activePresetId;
        final hasRule = preset.autoRule?.hasConditions ?? false;
        return ListTile(
          dense: true,
          selected: preset.id == _selectedPresetId,
          leading: Icon(
            isActive
                ? Icons.check_circle
                : hasRule
                    ? Icons.filter_alt
                    : Icons.tune,
          ),
          title: Text(
            preset.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            isActive
                ? LocaleKeys.miscPresetActivate.tr
                : hasRule
                    ? LocaleKeys.miscPresetAutoRuleEnabled.tr
                    : LocaleKeys.miscPresetNoRule.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => setState(() => _selectedPresetId = preset.id),
        );
      },
    );
  }

  Widget _buildSelectedDetails(MiscPreset? preset) {
    if (preset == null) return const SizedBox.shrink();
    final rule = preset.autoRule;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            preset.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            rule?.hasConditions == true
                ? LocaleKeys.miscPresetAutoRuleEnabled.tr
                : LocaleKeys.miscPresetNoRule.tr,
          ),
          if (rule?.fileNameContains.trim().isNotEmpty == true)
            Text(
              '${LocaleKeys.miscPresetFileNameContains.tr}: '
              '${rule!.fileNameContains}',
            ),
          if (rule?.requiresVideoMetadata == true)
            Text(LocaleKeys.miscPresetRuleHelp.tr),
        ],
      ),
    );
  }

  Widget _buildCorruptStorageNotice(String error) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.miscPresetStorageCorrupt.trParams({
                'error': error,
              }),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy
                    ? null
                    : () async {
                        final confirmed = await _confirm(
                          title: LocaleKeys.miscPresetResetStorage.tr,
                          message: LocaleKeys.miscPresetResetConfirm.tr,
                          confirmLabel: LocaleKeys.miscPresetResetStorage.tr,
                        );
                        if (confirmed == true) {
                          await _run(_controller.resetCorruptedStore);
                        }
                      },
                child: Text(LocaleKeys.miscPresetResetStorage.tr),
              ),
            ),
          ],
        ),
      );
}

class _PresetNameDialog extends StatefulWidget {
  const _PresetNameDialog({
    required this.title,
    required this.initialName,
  });

  final String title;
  final String initialName;

  @override
  State<_PresetNameDialog> createState() => _PresetNameDialogState();
}

class _PresetNameDialogState extends State<_PresetNameDialog> {
  late final _nameController = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          maxLength: MiscPreset.maxNameLength,
          decoration: InputDecoration(
            labelText: LocaleKeys.miscPresetName.tr,
            hintText: LocaleKeys.miscPresetNamePrompt.tr,
          ),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: _submit,
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      );

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty || name.length > MiscPreset.maxNameLength) {
      RpSnackbar.warning(message: LocaleKeys.miscPresetNameInvalid.tr);
      return;
    }
    Get.back(result: name);
  }
}

class MiscPresetRuleDialog extends StatefulWidget {
  const MiscPresetRuleDialog({
    required this.initialRule,
    super.key,
  });

  final MiscPresetRule? initialRule;

  @override
  State<MiscPresetRuleDialog> createState() => _MiscPresetRuleDialogState();
}

class _MiscPresetRuleDialogState extends State<MiscPresetRuleDialog> {
  final Map<String, TextEditingController> _fields = {};

  static const _fieldKeys = [
    'fileNameContains',
    'albumNameContains',
    'videoFourCc',
    'minDurationSeconds',
    'maxDurationSeconds',
    'minWidth',
    'maxWidth',
    'minHeight',
    'maxHeight',
    'minFramesPerSecond',
    'maxFramesPerSecond',
    'minAspectRatio',
    'maxAspectRatio',
  ];

  late String _powerSourceValue =
      widget.initialRule?.powerSource?.name ?? 'any';

  @override
  void initState() {
    super.initState();
    final values = widget.initialRule?.toJson() ?? const <String, dynamic>{};
    for (final key in _fieldKeys) {
      _fields[key] = TextEditingController(
        text: values[key]?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.miscPresetRuleTitle.tr),
        content: SizedBox(
          width: 520,
          height: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.miscPresetRuleHelp.tr),
                const SizedBox(height: 12),
                _textField(
                  'fileNameContains',
                  LocaleKeys.miscPresetFileNameContains,
                  numeric: false,
                ),
                _textField(
                  'albumNameContains',
                  LocaleKeys.miscPresetAlbumNameContains,
                  numeric: false,
                ),
                _textField(
                  'videoFourCc',
                  LocaleKeys.miscPresetFourCc,
                  numeric: false,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _powerSourceValue,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.miscPresetPowerSource.tr,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'any',
                      child: Text(LocaleKeys.miscPresetAnyPowerSource.tr),
                    ),
                    DropdownMenuItem(
                      value: PresetPowerSource.ac.name,
                      child: Text(LocaleKeys.miscPresetOnAcPower.tr),
                    ),
                    DropdownMenuItem(
                      value: PresetPowerSource.battery.name,
                      child: Text(LocaleKeys.miscPresetOnBattery.tr),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _powerSourceValue = value);
                    }
                  },
                ),
                _rangeFields(
                  LocaleKeys.miscPresetDuration,
                  'minDurationSeconds',
                  LocaleKeys.miscPresetMinDuration,
                  'maxDurationSeconds',
                  LocaleKeys.miscPresetMaxDuration,
                ),
                _rangeFields(
                  LocaleKeys.miscPresetVideoWidth,
                  'minWidth',
                  LocaleKeys.miscPresetMinWidth,
                  'maxWidth',
                  LocaleKeys.miscPresetMaxWidth,
                  integer: true,
                ),
                _rangeFields(
                  LocaleKeys.miscPresetVideoHeight,
                  'minHeight',
                  LocaleKeys.miscPresetMinHeight,
                  'maxHeight',
                  LocaleKeys.miscPresetMaxHeight,
                  integer: true,
                ),
                _rangeFields(
                  LocaleKeys.miscPresetFps,
                  'minFramesPerSecond',
                  LocaleKeys.miscPresetMinFps,
                  'maxFramesPerSecond',
                  LocaleKeys.miscPresetMaxFps,
                ),
                _rangeFields(
                  LocaleKeys.miscPresetAspectRatio,
                  'minAspectRatio',
                  LocaleKeys.miscPresetMinAspectRatio,
                  'maxAspectRatio',
                  LocaleKeys.miscPresetMaxAspectRatio,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: const MiscPresetRule()),
            child: Text(LocaleKeys.miscPresetNoRule.tr),
          ),
          TextButton(
            onPressed: Get.back,
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: _submit,
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      );

  Widget _rangeFields(
    String title,
    String minKey,
    String minLabelKey,
    String maxKey,
    String maxLabelKey, {
    bool integer = false,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(title.tr, style: Theme.of(context).textTheme.titleSmall),
          Row(
            children: [
              Expanded(
                child: _textField(
                  minKey,
                  minLabelKey,
                  integer: integer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _textField(
                  maxKey,
                  maxLabelKey,
                  integer: integer,
                ),
              ),
            ],
          ),
        ],
      );

  Widget _textField(
    String key,
    String labelKey, {
    bool numeric = true,
    bool integer = false,
  }) =>
      TextField(
        controller: _fields[key],
        keyboardType: numeric
            ? TextInputType.numberWithOptions(decimal: !integer)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: labelKey.tr,
          isDense: true,
        ),
      );

  void _submit() {
    try {
      final values = <String, dynamic>{
        'fileNameContains': _fields['fileNameContains']!.text.trim(),
        'albumNameContains': _fields['albumNameContains']!.text.trim(),
        'videoFourCc': _fields['videoFourCc']!.text.trim(),
        'powerSource': _powerSourceValue == 'any' ? null : _powerSourceValue,
        for (final key in _fieldKeys.skip(3))
          key: _parseNumber(
            key,
            _fields[key]!.text,
            integer: key == 'minWidth' ||
                key == 'maxWidth' ||
                key == 'minHeight' ||
                key == 'maxHeight',
          ),
      };
      final rule = MiscPresetRule.fromJson(values);
      if (!rule.hasConditions) {
        RpSnackbar.warning(message: LocaleKeys.miscPresetRuleInvalid.tr);
        return;
      }
      Get.back(result: rule);
    } on FormatException {
      RpSnackbar.warning(message: LocaleKeys.miscPresetRuleInvalid.tr);
    }
  }

  num? _parseNumber(
    String key,
    String input, {
    required bool integer,
  }) {
    final value = input.trim();
    if (value.isEmpty) return null;
    final parsed = integer ? int.tryParse(value) : double.tryParse(value);
    if (parsed == null) throw FormatException('Invalid value for $key.');
    return parsed;
  }
}
