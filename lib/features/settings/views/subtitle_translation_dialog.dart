import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:rein_player/core/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/subtitle_credentials_store.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/ass_subtitle_text_translation.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/helpers/subtitle_manual_sites.dart';
import 'package:rein_player/utils/helpers/subtitle_translation_api.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class SubtitleTranslationDialog extends StatefulWidget {
  const SubtitleTranslationDialog({super.key});

  @override
  State<SubtitleTranslationDialog> createState() =>
      _SubtitleTranslationDialogState();
}

class _SubtitleTranslationDialogState extends State<SubtitleTranslationDialog> {
  static const _settingsKey = 'subtitleTranslationSettings';
  final _credentials = SubtitleCredentialsStore();
  final _sourceController = TextEditingController(text: 'auto');
  final _targetController = TextEditingController(text: 'en');
  final _apiKeyController = TextEditingController();
  final _endpointController = TextEditingController();
  final _modelController = TextEditingController();
  final _regionController = TextEditingController();
  SubtitleTranslationProvider _provider = SubtitleTranslationProvider.microsoft;
  bool _loading = true;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _targetController.dispose();
    _apiKeyController.dispose();
    _endpointController.dispose();
    _modelController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final saved = GetStorage().read<Map<String, dynamic>>(_settingsKey);
      if (saved != null) {
        _provider = SubtitleTranslationProvider.values.firstWhere(
          (provider) => provider.name == saved['provider'],
          orElse: () => SubtitleTranslationProvider.microsoft,
        );
        _sourceController.text = saved['source'] as String? ?? 'auto';
        _targetController.text = saved['target'] as String? ?? 'en';
        _endpointController.text = saved['endpoint'] as String? ?? '';
        _modelController.text = saved['model'] as String? ?? '';
        _regionController.text = saved['region'] as String? ?? '';
      }
      _apiKeyController.text =
          await _credentials.readTranslationApiKey(_provider.name) ?? '';
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _changeProvider(SubtitleTranslationProvider? provider) async {
    if (provider == null) return;
    setState(() {
      _provider = provider;
      _apiKeyController.clear();
    });
    try {
      _apiKeyController.text =
          await _credentials.readTranslationApiKey(provider.name) ?? '';
    } catch (error) {
      if (mounted) _showFailure(error);
    }
  }

  Future<void> _saveSettings() async {
    await _credentials.saveTranslationApiKey(
      _provider.name,
      _apiKeyController.text.trim(),
    );
    await GetStorage().write(_settingsKey, {
      'provider': _provider.name,
      'source': _sourceController.text.trim(),
      'target': _targetController.text.trim(),
      'endpoint': _endpointController.text.trim(),
      'model': _modelController.text.trim(),
      'region': _regionController.text.trim(),
    });
  }

  Future<void> _translateFile() async {
    setState(() => _working = true);
    SubtitleTranslationApi? api;
    try {
      await _saveSettings();
      final selection = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['srt', 'vtt', 'ass', 'ssa'],
      );
      final inputPath = selection.single.path;
      if (inputPath == null) return;
      final format = SubtitleDocumentFormatFromPath.fromPath(inputPath);
      final document = SubtitleDocument.parse(
        await File(inputPath).readAsString(),
        format: format,
      );
      final cues = document.cues;
      final indexes = [
        for (var index = 0; index < cues.length; index++)
          if (cues[index].text.trim().isNotEmpty) index,
      ];
      if (indexes.isEmpty) {
        throw const FormatException('The selected subtitle has no text cues.');
      }

      final isAss =
          format == SubtitleDocumentFormat.ass ||
          format == SubtitleDocumentFormat.ssa;
      final protectedAssTexts = <int, AssSubtitleTextTranslation>{};
      final translatableIndexes = <int>[];
      final texts = <String>[];
      for (final index in indexes) {
        if (isAss) {
          final protected = AssSubtitleTextTranslation.protect(
            cues[index].text,
            cueIndex: index,
          );
          if (!protected.hasTranslatableText) continue;
          protectedAssTexts[index] = protected;
          texts.add(protected.text);
        } else {
          texts.add(cues[index].text);
        }
        translatableIndexes.add(index);
      }
      if (texts.isEmpty) {
        throw const FormatException(
          'The selected subtitle has no translatable text.',
        );
      }

      api = SubtitleTranslationApi();
      final translated = await api.translate(
        provider: _provider,
        texts: texts,
        targetLanguage: _targetController.text,
        sourceLanguage: _sourceController.text.trim().isEmpty
            ? 'auto'
            : _sourceController.text.trim(),
        apiKey: _apiKeyController.text,
        endpoint: _endpointController.text,
        model: _modelController.text,
        regionOrFolderId: _regionController.text,
      );
      for (var index = 0; index < translatableIndexes.length; index++) {
        final cueIndex = translatableIndexes[index];
        cues[cueIndex].text =
            protectedAssTexts[cueIndex]?.restore(translated[index]) ??
            translated[index];
      }

      final originalName = inputPath.split('/').last;
      final savePath = await FilePicker.saveFile(
        fileName: 'translated_$originalName',
        bytes: Uint8List(0),
        type: FileType.custom,
        allowedExtensions: [format.extension],
      );
      if (savePath == null) return;
      final selectedPath = savePath.toFilePath();
      final extension = format.extension;
      final normalizedPath = selectedPath.toLowerCase().endsWith('.$extension')
          ? selectedPath
          : '$selectedPath.$extension';
      await File(normalizedPath)
          .writeAsString(document.serialize(), flush: true);
      await SubtitleController.to.loadSubtitleFromPath(normalizedPath);
      if (mounted) {
        RpSnackbar.success(message: LocaleKeys.subtitleEditorSaved.tr);
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      api?.close();
      if (mounted) setState(() => _working = false);
    }
  }

  void _showFailure(Object error) {
    RpSnackbar.error(
      message: LocaleKeys.subtitleTranslationFailed.trParams({
        'error': error.toString(),
      }),
    );
  }

  Future<void> _openManualSites() => showSubtitleManualSitesDialog(
    context: context,
    title: LocaleKeys.subtitleTranslationManualSites.tr,
    sites: subtitleTranslationManualSites,
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: SizedBox(
        width: math.min(size.width * 0.9, 650),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        LocaleKeys.subtitleTranslationTitle.tr,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: RpColors.white),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<SubtitleTranslationProvider>(
                        initialValue: _provider,
                        decoration: InputDecoration(
                          labelText: LocaleKeys.subtitleTranslationProvider.tr,
                        ),
                        items: [
                          for (final provider
                              in SubtitleTranslationProvider.values)
                            DropdownMenuItem(
                              value: provider,
                              child: Text(_providerLabel(provider)),
                            ),
                        ],
                        onChanged: _working ? null : _changeProvider,
                      ),
                      if (_provider == SubtitleTranslationProvider.manual)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            LocaleKeys.subtitleTranslationManualHelp.tr,
                            style: const TextStyle(color: RpColors.white_300),
                          ),
                        ),
                      if (_provider == SubtitleTranslationProvider.deepl)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            LocaleKeys.subtitleTranslationDeepLHelp.tr,
                            style: const TextStyle(color: RpColors.white_300),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          LocaleKeys.subtitleTranslationNaverUnavailable.tr,
                          style: const TextStyle(color: RpColors.white_300),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _sourceController,
                              decoration: InputDecoration(
                                labelText:
                                    LocaleKeys.subtitleTranslationSource.tr,
                                hintText: 'auto',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _targetController,
                              decoration: InputDecoration(
                                labelText:
                                    LocaleKeys.subtitleTranslationTarget.tr,
                                hintText: 'en',
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: TextField(
                          controller: _apiKeyController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: LocaleKeys.subtitleTranslationApiKey.tr,
                          ),
                        ),
                      ),
                      if (_provider ==
                              SubtitleTranslationProvider.libreTranslate ||
                          _provider == SubtitleTranslationProvider.lmStudio ||
                          _provider == SubtitleTranslationProvider.manual ||
                          _provider == SubtitleTranslationProvider.deepl)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: TextField(
                            controller: _endpointController,
                            decoration: InputDecoration(
                              labelText:
                                  LocaleKeys.subtitleTranslationEndpoint.tr,
                              hintText:
                                  _provider ==
                                      SubtitleTranslationProvider.lmStudio
                                  ? 'http://localhost:1234/v1'
                                  : 'https://your-service.example',
                            ),
                          ),
                        ),
                      if (_provider == SubtitleTranslationProvider.lmStudio)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: TextField(
                            controller: _modelController,
                            decoration: InputDecoration(
                              labelText: LocaleKeys.subtitleTranslationModel.tr,
                            ),
                          ),
                        ),
                      if (_provider == SubtitleTranslationProvider.microsoft ||
                          _provider == SubtitleTranslationProvider.yandex)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: TextField(
                            controller: _regionController,
                            decoration: InputDecoration(
                              labelText:
                                  _provider ==
                                      SubtitleTranslationProvider.yandex
                                  ? LocaleKeys.subtitleTranslationFolderId.tr
                                  : LocaleKeys.subtitleTranslationRegion.tr,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _working ? null : _translateFile,
                        icon: _working
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.translate),
                        label: Text(LocaleKeys.subtitleTranslationTranslate.tr),
                      ),
                      TextButton.icon(
                        onPressed: _working ? null : _openManualSites,
                        icon: const Icon(Icons.public),
                        label: Text(
                          LocaleKeys.subtitleTranslationManualSites.tr,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _working
                            ? null
                            : () => Navigator.pop(context),
                        child: Text(LocaleKeys.close.tr),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  static String _providerLabel(SubtitleTranslationProvider provider) =>
      switch (provider) {
        SubtitleTranslationProvider.microsoft => 'Microsoft Translator',
        SubtitleTranslationProvider.deepl => 'DeepL',
        SubtitleTranslationProvider.google => 'Google Translate',
        SubtitleTranslationProvider.libreTranslate => 'LibreTranslate',
        SubtitleTranslationProvider.lmStudio => 'LM Studio',
        SubtitleTranslationProvider.yandex => 'Yandex Cloud Translate',
        SubtitleTranslationProvider.manual => 'Manual (LibreTranslate API)',
      };
}
