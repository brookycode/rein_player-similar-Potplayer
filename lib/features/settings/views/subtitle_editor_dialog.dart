import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:rein_player/core/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class SubtitleEditorDialog extends StatefulWidget {
  const SubtitleEditorDialog({super.key});

  @override
  State<SubtitleEditorDialog> createState() => _SubtitleEditorDialogState();
}

class _SubtitleEditorDialogState extends State<SubtitleEditorDialog> {
  final _startController = TextEditingController();
  final _endController = TextEditingController();
  final _textController = TextEditingController();
  SubtitleDocument? _document;
  String? _filePath;
  int _selectedCueIndex = -1;
  bool _dirty = false;
  bool _allowPop = false;
  bool _closePromptOpen = false;

  SubtitleCue? get _selectedCue {
    final document = _document;
    if (document == null ||
        _selectedCueIndex < 0 ||
        _selectedCueIndex >= document.cues.length) {
      return null;
    }
    return document.cues[_selectedCueIndex];
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _openSubtitle() async {
    if (_dirty && !await _confirmDiscard()) return;
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['srt', 'vtt', 'ass', 'ssa'],
      );
      final path = result.single.path;
      if (path == null) return;
      final format = SubtitleDocumentFormatFromPath.fromPath(path);
      final document = SubtitleDocument.parse(
        await File(path).readAsString(),
        format: format,
      );
      if (!mounted) return;
      setState(() {
        _document = document;
        _filePath = path;
        _selectedCueIndex = document.cues.isEmpty ? -1 : 0;
        _dirty = false;
      });
      _loadSelectedCue();
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.subtitleEditorOpenFailed.trParams({
            'error': error.toString(),
          }),
        );
      }
    }
  }

  Future<void> _save({bool saveAs = false}) async {
    final document = _document;
    if (document == null) return;
    if (_selectedCue != null && !_isTimeRangeValid) {
      RpSnackbar.warning(message: LocaleKeys.subtitleEditorInvalidTime.tr);
      return;
    }

    try {
      var path = _filePath;
      if (saveAs || path == null) {
        final currentName = path?.split(RegExp(r'[/\\]')).last;
        final saveUri = await FilePicker.saveFile(
          dialogTitle: LocaleKeys.subtitleEditorSaveAs.tr,
          fileName: currentName ?? 'subtitle.${document.format.extension}',
          bytes: Uint8List(0),
          type: FileType.custom,
          allowedExtensions: [document.format.extension],
        );
        if (saveUri == null) return;
        final selectedPath = saveUri.toFilePath();
        path = selectedPath;
        final expectedExtension = '.${document.format.extension}';
        if (!path.toLowerCase().endsWith(expectedExtension)) {
          path = '$path$expectedExtension';
        }
      }

      await File(path).writeAsString(document.serialize(), flush: true);
      if (!mounted) return;
      setState(() {
        _filePath = path;
        _dirty = false;
      });
      RpSnackbar.success(message: LocaleKeys.subtitleEditorSaved.tr);
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.subtitleEditorSaveFailed.trParams({
            'error': error.toString(),
          }),
        );
      }
    }
  }

  Future<void> _shiftAllCues() async {
    final document = _document;
    if (document == null || document.cues.isEmpty) return;
    if (_selectedCue != null && !_isTimeRangeValid) {
      RpSnackbar.warning(message: LocaleKeys.subtitleEditorInvalidTime.tr);
      return;
    }
    final offsetController = TextEditingController(text: '500');
    var invalidOffset = false;
    final offset = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            LocaleKeys.subtitleEditorShiftAll.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: offsetController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: LocaleKeys.subtitleEditorShiftOffset.tr,
                  helperText: LocaleKeys.subtitleEditorShiftOffsetHelp.tr,
                ),
                onChanged: (_) => setDialogState(() => invalidOffset = false),
              ),
              if (invalidOffset)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      LocaleKeys.subtitleEditorShiftOffsetInvalid.tr,
                      style: const TextStyle(color: RpColors.red),
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(LocaleKeys.cancel.tr),
            ),
            FilledButton(
              onPressed: () {
                final milliseconds = int.tryParse(offsetController.text.trim());
                if (milliseconds == null) {
                  setDialogState(() => invalidOffset = true);
                  return;
                }
                Navigator.pop(context, milliseconds);
              },
              child: Text(LocaleKeys.confirm.tr),
            ),
          ],
        ),
      ),
    );
    offsetController.dispose();
    if (offset == null || !mounted) return;

    try {
      document.shiftAllCues(offset);
      setState(() => _dirty = true);
      _loadSelectedCue();
    } on FormatException catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleEditorShiftInvalid.trParams({
          'error': error.message,
        }),
      );
    }
  }

  bool get _isTimeRangeValid {
    final start = parseSubtitleTimestamp(_startController.text);
    final end = parseSubtitleTimestamp(_endController.text);
    return start != null && end != null && end >= start;
  }

  void _updateTime({required bool isStart, required String value}) {
    final cue = _selectedCue;
    final parsed = parseSubtitleTimestamp(value);
    if (cue != null && parsed != null) {
      if (isStart) {
        cue.startMilliseconds = parsed;
      } else {
        cue.endMilliseconds = parsed;
      }
    }
    setState(() => _dirty = true);
  }

  void _loadSelectedCue() {
    final cue = _selectedCue;
    final format = _document?.format;
    _startController.text = cue == null || format == null
        ? ''
        : _formatTime(cue.startMilliseconds, format);
    _endController.text = cue == null || format == null
        ? ''
        : _formatTime(cue.endMilliseconds, format);
    _textController.text = cue?.text ?? '';
  }

  void _addCue() {
    final document = _document;
    if (document == null) return;
    setState(() {
      document.addCue();
      _selectedCueIndex = document.cues.length - 1;
      _dirty = true;
    });
    _loadSelectedCue();
  }

  void _deleteCue() {
    final document = _document;
    final cue = _selectedCue;
    if (document == null || cue == null) return;
    setState(() {
      document.removeCue(cue);
      _selectedCueIndex = math.min(_selectedCueIndex, document.cues.length - 1);
      _dirty = true;
    });
    _loadSelectedCue();
  }

  Future<bool> _confirmDiscard() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: RpColors.gray_900,
            content: Text(
              LocaleKeys.subtitleEditorDiscardChanges.tr,
              style: const TextStyle(color: RpColors.white),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(LocaleKeys.cancel.tr),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(LocaleKeys.confirm.tr),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _requestClose() async {
    if (_closePromptOpen) return;
    _closePromptOpen = true;
    final shouldClose = !_dirty || await _confirmDiscard();
    _closePromptOpen = false;
    if (!mounted || !shouldClose) return;
    setState(() => _allowPop = true);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final width = math.min(screenSize.width * 0.9, 960.0);
    final height = math.min(screenSize.height * 0.86, 720.0);
    final document = _document;
    final cues = document?.cues ?? const <SubtitleCue>[];

    return PopScope<Object?>(
      canPop: !_dirty || _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
      },
      child: Dialog(
        backgroundColor: RpColors.gray_900,
        child: SizedBox(
          width: width,
          height: height,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        LocaleKeys.subtitleEditorTitle.tr,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: RpColors.white),
                      ),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.close.tr,
                      onPressed: _requestClose,
                      icon: const Icon(Icons.close, color: RpColors.white),
                    ),
                  ],
                ),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _openSubtitle,
                      icon: const Icon(Icons.folder_open),
                      label: Text(LocaleKeys.subtitleEditorOpen.tr),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: LocaleKeys.subtitleEditorAddCue.tr,
                      onPressed: document == null ? null : _addCue,
                      icon: const Icon(Icons.add),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.subtitleEditorDeleteCue.tr,
                      onPressed: _selectedCue == null ? null : _deleteCue,
                      icon: const Icon(Icons.delete_outline),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.subtitleEditorShiftAll.tr,
                      onPressed: cues.isEmpty ? null : _shiftAllCues,
                      icon: const Icon(Icons.schedule),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: document == null
                          ? null
                          : () => _save(saveAs: true),
                      child: Text(LocaleKeys.subtitleEditorSaveAs.tr),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: document == null ? null : () => _save(),
                      icon: const Icon(Icons.save),
                      label: Text(LocaleKeys.save.tr),
                    ),
                  ],
                ),
                if (_filePath != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _filePath!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: RpColors.white_300),
                      ),
                    ),
                  ),
                const Divider(color: RpColors.gray_800),
                Expanded(
                  child: document == null
                      ? Center(
                          child: Text(
                            LocaleKeys.subtitleEditorNoCues.tr,
                            style: const TextStyle(color: RpColors.white_300),
                          ),
                        )
                      : Row(
                          children: [
                            SizedBox(
                              width: math.min(width * 0.28, 240.0),
                              child: ListView.builder(
                                itemCount: cues.length,
                                itemBuilder: (context, index) => ListTile(
                                  dense: true,
                                  selected: index == _selectedCueIndex,
                                  selectedTileColor: RpColors.gray_800,
                                  title: Text(
                                    LocaleKeys.subtitleEditorCueNumber.trParams(
                                      {'number': '${index + 1}'},
                                    ),
                                    style: const TextStyle(
                                      color: RpColors.white,
                                    ),
                                  ),
                                  subtitle: Text(
                                    cues[index].text.replaceAll('\n', ' '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: RpColors.white_300,
                                    ),
                                  ),
                                  onTap: () {
                                    setState(() => _selectedCueIndex = index);
                                    _loadSelectedCue();
                                  },
                                ),
                              ),
                            ),
                            const VerticalDivider(color: RpColors.gray_800),
                            Expanded(
                              child: _selectedCue == null
                                  ? Center(
                                      child: Text(
                                        LocaleKeys.subtitleEditorNoCues.tr,
                                        style: const TextStyle(
                                          color: RpColors.white_300,
                                        ),
                                      ),
                                    )
                                  : _buildCueFields(),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCueFields() {
    final invalidTime = !_isTimeRangeValid;
    const inputDecoration = InputDecoration(
      filled: true,
      fillColor: RpColors.gray_800,
      border: OutlineInputBorder(),
      labelStyle: TextStyle(color: RpColors.white_300),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _startController,
                  decoration: inputDecoration.copyWith(
                    labelText: LocaleKeys.subtitleEditorStart.tr,
                  ),
                  style: const TextStyle(color: RpColors.white),
                  onChanged: (value) =>
                      _updateTime(isStart: true, value: value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _endController,
                  decoration: inputDecoration.copyWith(
                    labelText: LocaleKeys.subtitleEditorEnd.tr,
                  ),
                  style: const TextStyle(color: RpColors.white),
                  onChanged: (value) =>
                      _updateTime(isStart: false, value: value),
                ),
              ),
            ],
          ),
          if (invalidTime)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                LocaleKeys.subtitleEditorInvalidTime.tr,
                style: const TextStyle(color: RpColors.red),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: TextField(
              controller: _textController,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: inputDecoration.copyWith(
                labelText: LocaleKeys.subtitleEditorText.tr,
                alignLabelWithHint: true,
              ),
              style: const TextStyle(color: RpColors.white),
              onChanged: (value) {
                final cue = _selectedCue;
                if (cue == null) return;
                cue.text = value;
                setState(() => _dirty = true);
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _formatTime(int milliseconds, SubtitleDocumentFormat format) {
  final hours = milliseconds ~/ 3600000;
  final minutes = (milliseconds ~/ 60000) % 60;
  final seconds = (milliseconds ~/ 1000) % 60;
  final fraction = milliseconds % 1000;
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  if (format == SubtitleDocumentFormat.ass ||
      format == SubtitleDocumentFormat.ssa) {
    return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}.'
        '${(fraction ~/ 10).toString().padLeft(2, '0')}';
  }
  return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}.'
      '${fraction.toString().padLeft(3, '0')}';
}
