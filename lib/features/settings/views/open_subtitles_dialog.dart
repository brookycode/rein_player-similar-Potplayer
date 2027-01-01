import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:rein_player/core/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/subtitle_credentials_store.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/open_subtitles_api.dart';
import 'package:rein_player/utils/helpers/open_subtitles_hash.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/helpers/subtitle_manual_sites.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class OpenSubtitlesDialog extends StatefulWidget {
  const OpenSubtitlesDialog({super.key});

  @override
  State<OpenSubtitlesDialog> createState() => _OpenSubtitlesDialogState();
}

class _OpenSubtitlesDialogState extends State<OpenSubtitlesDialog> {
  final _credentials = SubtitleCredentialsStore();
  final _queryController = TextEditingController();
  final _languageController = TextEditingController(text: 'eng');
  List<OpenSubtitleSearchResult> _results = const [];
  bool _isSearching = false;

  @override
  void dispose() {
    _queryController.dispose();
    _languageController.dispose();
    super.dispose();
  }

  Future<void> _openSettings() async {
    await showDialog<bool>(
      context: context,
      builder: (context) => const OpenSubtitlesSettingsDialog(),
    );
  }

  Future<void> _openManualSites() => showSubtitleManualSitesDialog(
    context: context,
    title: LocaleKeys.subtitleOnlineManualSites.tr,
    sites: subtitleSearchManualSites,
  );

  Future<void> _search() async {
    if (_isSearching) return;
    setState(() => _isSearching = true);
    OpenSubtitlesApi? api;
    try {
      final apiKey = await _credentials.readOpenSubtitlesApiKey();
      if (apiKey == null) {
        if (mounted) {
          RpSnackbar.warning(message: LocaleKeys.subtitleOnlineApiKey.tr);
        }
        return;
      }
      api = OpenSubtitlesApi(apiKey: apiKey);
      final results = await api.search(
        query: _queryController.text,
        language: _languageController.text,
      );
      if (mounted) setState(() => _results = results);
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      api?.close();
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _searchByCurrentFile() async {
    if (_isSearching) return;
    setState(() => _isSearching = true);
    OpenSubtitlesApi? api;
    try {
      final apiKey = await _credentials.readOpenSubtitlesApiKey();
      if (apiKey == null) {
        if (mounted) {
          RpSnackbar.warning(message: LocaleKeys.subtitleOnlineApiKey.tr);
        }
        return;
      }

      final media = VideoAndControlController.to.currentVideo.value;
      if (media == null) {
        throw StateError('Load a local media file before searching by hash.');
      }
      final mediaUri = Uri.tryParse(media.location);
      final mediaPath = mediaUri?.scheme == 'file'
          ? mediaUri!.toFilePath()
          : media.location;
      if (mediaUri != null && mediaUri.hasScheme && mediaUri.scheme != 'file') {
        throw const FormatException(
          'OpenSubtitles hash search supports local media files only.',
        );
      }
      if (await FileSystemEntity.type(mediaPath, followLinks: true) !=
          FileSystemEntityType.file) {
        throw const FormatException(
          'The current media is not an accessible local file.',
        );
      }

      final fileHash = await OpenSubtitlesHash.fromFile(File(mediaPath));
      api = OpenSubtitlesApi(apiKey: apiKey);
      final results = await api.searchByHash(
        movieHash: fileHash.movieHash,
        movieByteSize: fileHash.byteSize,
        language: _languageController.text,
      );
      if (mounted) {
        setState(() {
          _queryController.clear();
          _results = results;
        });
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      api?.close();
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _download(OpenSubtitleSearchResult result) async {
    OpenSubtitlesApi? api;
    try {
      final apiKey = await _credentials.readOpenSubtitlesApiKey();
      final username = await _credentials.readOpenSubtitlesUsername();
      final password = await _credentials.readOpenSubtitlesPassword();
      if (apiKey == null || username == null || password == null) {
        if (mounted) {
          RpSnackbar.warning(message: LocaleKeys.subtitleOnlineSettings.tr);
          await _openSettings();
        }
        return;
      }
      api = OpenSubtitlesApi(apiKey: apiKey);
      final subtitle = await api.download(
        fileId: result.fileId,
        username: username,
        password: password,
      );
      final extension = subtitle.fileName.split('.').last.toLowerCase();
      if (!const {'srt', 'vtt', 'ass', 'ssa'}.contains(extension)) {
        throw FormatException(
          'The downloaded format .$extension is not supported.',
        );
      }
      final format = SubtitleDocumentFormatFromPath.fromPath(subtitle.fileName);
      SubtitleDocument.parse(subtitle.contents, format: format);

      final path = await FilePicker.saveFile(
        fileName: subtitle.fileName,
        bytes: Uint8List(0),
        type: FileType.custom,
        allowedExtensions: [extension],
      );
      if (path == null) return;
      final selectedPath = path.toFilePath();
      final expectedExtension = '.$extension';
      final savePath = selectedPath.toLowerCase().endsWith(expectedExtension)
          ? selectedPath
          : '$selectedPath$expectedExtension';
      await File(savePath).writeAsString(subtitle.contents, flush: true);
      await SubtitleController.to.loadSubtitleFromPath(savePath);
      if (mounted) {
        RpSnackbar.success(message: LocaleKeys.subtitleEditorSaved.tr);
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      api?.close();
    }
  }

  void _showFailure(Object error) {
    RpSnackbar.error(
      message: LocaleKeys.subtitleOnlineFailed.trParams({
        'error': error.toString(),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final width = math.min(screenSize.width * 0.9, 820.0);
    final height = math.min(screenSize.height * 0.8, 650.0);
    return Dialog(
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
                      LocaleKeys.subtitleOnlineSearchTitle.tr,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: RpColors.white),
                    ),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.subtitleOnlineSettings.tr,
                    onPressed: _openSettings,
                    icon: const Icon(Icons.key, color: RpColors.white),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.subtitleOnlineManualSites.tr,
                    onPressed: _openManualSites,
                    icon: const Icon(Icons.public, color: RpColors.white),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.close.tr,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: RpColors.white),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.subtitleOnlineQuery.tr,
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 150,
                    child: TextField(
                      controller: _languageController,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.subtitleOnlineLanguage.tr,
                        hintText: LocaleKeys.subtitleOnlineLanguageHint.tr,
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _isSearching ? null : _search,
                    child: _isSearching
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(LocaleKeys.subtitleOnlineSearch.tr),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.subtitleOnlineHashSearchHelp.tr,
                    onPressed: _isSearching ? null : _searchByCurrentFile,
                    icon: const Icon(Icons.fingerprint),
                  ),
                ],
              ),
              const Divider(color: RpColors.gray_800),
              Expanded(
                child: _results.isEmpty
                    ? Center(
                        child: _isSearching
                            ? const CircularProgressIndicator()
                            : Text(
                                LocaleKeys.subtitleOnlineNoResults.tr,
                                style: const TextStyle(
                                  color: RpColors.white_300,
                                ),
                              ),
                      )
                    : ListView.separated(
                        itemCount: _results.length,
                        separatorBuilder: (_, _) =>
                            const Divider(color: RpColors.gray_800),
                        itemBuilder: (context, index) {
                          final result = _results[index];
                          return ListTile(
                            title: Text(
                              result.release,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: RpColors.white),
                            ),
                            subtitle: Text(
                              '${result.language} · ${result.format} · '
                              '${result.downloadCount} downloads',
                              style: const TextStyle(color: RpColors.white_300),
                            ),
                            trailing: IconButton(
                              tooltip: LocaleKeys.subtitleOnlineDownload.tr,
                              onPressed: () => _download(result),
                              icon: const Icon(Icons.download),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OpenSubtitlesSettingsDialog extends StatefulWidget {
  const OpenSubtitlesSettingsDialog({super.key});

  @override
  State<OpenSubtitlesSettingsDialog> createState() =>
      _OpenSubtitlesSettingsDialogState();
}

class _OpenSubtitlesSettingsDialogState
    extends State<OpenSubtitlesSettingsDialog> {
  final _credentials = SubtitleCredentialsStore();
  final _apiKeyController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([
        _credentials.readOpenSubtitlesApiKey(),
        _credentials.readOpenSubtitlesUsername(),
        _credentials.readOpenSubtitlesPassword(),
      ]);
      if (!mounted) return;
      _apiKeyController.text = values[0] ?? '';
      _usernameController.text = values[1] ?? '';
      _passwordController.text = values[2] ?? '';
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.subtitleOnlineFailed.trParams({
            'error': error.toString(),
          }),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _credentials.saveOpenSubtitles(
        apiKey: _apiKeyController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      RpSnackbar.success(message: LocaleKeys.subtitleOnlineSettingsSaved.tr);
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.subtitleOnlineFailed.trParams({
            'error': error.toString(),
          }),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: RpColors.gray_900,
      title: Text(
        LocaleKeys.subtitleOnlineSettings.tr,
        style: const TextStyle(color: RpColors.white),
      ),
      content: SizedBox(
        width: 440,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _apiKeyController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.subtitleOnlineApiKey.tr,
                    ),
                  ),
                  TextField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.subtitleOnlineUsername.tr,
                    ),
                  ),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.subtitleOnlinePassword.tr,
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton(
          onPressed: _loading || _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(LocaleKeys.save.tr),
        ),
      ],
    );
  }
}
