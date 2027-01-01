import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:rein_player/core/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/subtitle_credentials_store.dart';
import 'package:rein_player/features/playback/controller/live_subtitle_transcription_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/helpers/subtitle_transcription_service.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _TranscriptionEngine {
  whisperCppCpu,
  whisperCppBlas,
  whisperCppVulkan,
  whisperCppCuda,
  customCli,
  openAi,
}

class SubtitleTranscriptionDialog extends StatefulWidget {
  const SubtitleTranscriptionDialog({super.key});

  @override
  State<SubtitleTranscriptionDialog> createState() =>
      _SubtitleTranscriptionDialogState();
}

class _SubtitleTranscriptionDialogState
    extends State<SubtitleTranscriptionDialog> {
  static const _settingsKey = 'subtitleTranscriptionSettings';
  final _credentials = SubtitleCredentialsStore();
  final _mediaController = TextEditingController();
  final _executableController = TextEditingController(text: 'whisper-cli');
  final _modelController = TextEditingController();
  final _argumentsController = TextEditingController(
    text:
        '-m\n{model}\n-f\n{input}\n-l\n{language}\n'
        '--output-srt\n--output-file\n{output}',
  );
  final _apiKeyController = TextEditingController();
  final _service = const SubtitleTranscriptionService();
  _TranscriptionEngine _engine = _TranscriptionEngine.whisperCppCpu;
  final Map<String, String> _engineExecutables = {
    for (final engine in _TranscriptionEngine.values)
      engine.name: 'whisper-cli',
  };
  List<SubtitleAudioStream> _audioStreams = const [];
  int _audioStreamIndex = -1;
  String _modelVariant = 'tiny';
  String _language = 'auto';
  bool _allowRemoteUpload = false;
  bool _loading = true;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _mediaController.dispose();
    _executableController.dispose();
    _modelController.dispose();
    _argumentsController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final saved = GetStorage().read<Map<String, dynamic>>(_settingsKey);
      if (saved != null) {
        _engine = _TranscriptionEngine.values.firstWhere(
          (engine) =>
              engine.name ==
              (saved['engine'] == 'whisperCpp'
                  ? _TranscriptionEngine.whisperCppCpu.name
                  : saved['engine']),
          orElse: () => _TranscriptionEngine.whisperCppCpu,
        );
        final savedExecutables = saved['executables'];
        if (savedExecutables is Map) {
          for (final entry in savedExecutables.entries) {
            if (entry.key is String && entry.value is String) {
              _engineExecutables[entry.key as String] = entry.value as String;
            }
          }
        }
        final legacyExecutable = saved['executable'] as String?;
        if (legacyExecutable != null) {
          _engineExecutables[_engine.name] = legacyExecutable;
        }
        _executableController.text =
            _engineExecutables[_engine.name] ?? 'whisper-cli';
        final savedModelPath = saved['model'] as String? ?? '';
        _modelVariant =
            _modelVariantFromPath(savedModelPath) ??
            _validModelVariant(saved['modelVariant'] as String?) ??
            'tiny';
        _modelController.text = savedModelPath.isEmpty
            ? _defaultModelPath(_modelVariant)
            : savedModelPath;
        _argumentsController.text =
            saved['arguments'] as String? ?? _argumentsController.text;
        _language = _validLanguage(saved['language'] as String?) ?? 'auto';
        final savedAudioStreamIndex = saved['audioStreamIndex'];
        if (savedAudioStreamIndex is int &&
            savedAudioStreamIndex >= -1 &&
            savedAudioStreamIndex <=
                SubtitleTranscriptionService.maximumAudioStreamIndex) {
          _audioStreamIndex = savedAudioStreamIndex;
        }
      }
      _apiKeyController.text =
          await _credentials.readOpenAiTranscriptionApiKey() ?? '';
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    _engineExecutables[_engine.name] = _executableController.text.trim();
    await _credentials.saveOpenAiTranscriptionApiKey(
      _apiKeyController.text.trim(),
    );
    await GetStorage().write(_settingsKey, {
      'engine': _engine.name,
      'executable': _executableController.text.trim(),
      'executables': _engineExecutables,
      'model': _modelController.text.trim(),
      'modelVariant': _modelVariant,
      'arguments': _argumentsController.text,
      'language': _language,
      'audioStreamIndex': _audioStreamIndex,
    });
  }

  Future<void> _chooseMedia() async {
    final result = await FilePicker.pickFiles(type: FileType.media);
    final path = result.single.path;
    if (path != null && mounted) {
      _mediaController.text = path;
      await _inspectAudioStreams();
    }
  }

  Future<void> _inspectAudioStreams() async {
    setState(() => _working = true);
    try {
      final mediaPath = _mediaController.text.trim().isEmpty
          ? _currentLocalMediaPath()
          : _mediaController.text.trim();
      if (mediaPath == null || mediaPath.isEmpty) {
        throw const FormatException(
          'Choose a local media file or start local playback first.',
        );
      }
      _mediaController.text = mediaPath;
      final streams = await _service.listAudioStreams(mediaPath: mediaPath);
      if (!mounted) return;
      setState(() {
        _audioStreams = streams;
        if (_audioStreamIndex >= streams.length) {
          _audioStreamIndex = -1;
        }
      });
      if (streams.isEmpty) {
        throw const FormatException('The selected file has no audio streams.');
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  String _audioStreamLabel(SubtitleAudioStream stream) {
    final details = [
      if (stream.title.isNotEmpty) stream.title,
      if (stream.language.isNotEmpty) stream.language,
      if (stream.codec.isNotEmpty) stream.codec,
      'stream ${stream.streamIndex}',
    ].join(' · ');
    return '${LocaleKeys.subtitleTranscriptionAudioTrack.trParams({'number': '${stream.audioIndex + 1}'})} · $details';
  }

  String? _currentLocalMediaPath() {
    final media = VideoAndControlController.to.currentVideo.value;
    if (media == null || media.sourceDevice != null) return null;
    final location = media.playbackLocation ?? media.location;
    final uri = Uri.tryParse(location);
    if (uri != null && uri.scheme == 'file') return uri.toFilePath();
    if (uri != null && uri.hasScheme) return null;
    return path.normalize(path.absolute(location));
  }

  Future<void> _chooseModelFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['bin'],
    );
    final modelPath = result.single.path;
    if (modelPath != null && mounted) {
      setState(() {
        _modelController.text = modelPath;
        _modelVariant = _modelVariantFromPath(modelPath) ?? _modelVariant;
      });
    }
  }

  void _changeModelVariant(String? model) {
    if (model == null || model == _modelVariant) return;
    final oldDefaultPath = _defaultModelPath(_modelVariant);
    if (_modelController.text.trim().isEmpty ||
        path.normalize(_modelController.text) ==
            path.normalize(oldDefaultPath)) {
      _modelController.text = _defaultModelPath(model);
    }
    setState(() => _modelVariant = model);
  }

  bool get _usesWhisperCpp =>
      _engine == _TranscriptionEngine.whisperCppCpu ||
      _engine == _TranscriptionEngine.whisperCppBlas ||
      _engine == _TranscriptionEngine.whisperCppVulkan ||
      _engine == _TranscriptionEngine.whisperCppCuda;

  void _selectEngine(_TranscriptionEngine engine) {
    if (engine == _engine) return;
    _engineExecutables[_engine.name] = _executableController.text.trim();
    setState(() {
      _engine = engine;
      _executableController.text =
          _engineExecutables[engine.name] ?? 'whisper-cli';
    });
  }

  String _engineLabelFor(_TranscriptionEngine engine) => switch (engine) {
    _TranscriptionEngine.whisperCppCpu =>
      LocaleKeys.subtitleTranscriptionWhisperCpu.tr,
    _TranscriptionEngine.whisperCppBlas =>
      LocaleKeys.subtitleTranscriptionWhisperBlas.tr,
    _TranscriptionEngine.whisperCppVulkan =>
      LocaleKeys.subtitleTranscriptionWhisperVulkan.tr,
    _TranscriptionEngine.whisperCppCuda =>
      LocaleKeys.subtitleTranscriptionWhisperCuda.tr,
    _TranscriptionEngine.customCli => LocaleKeys.subtitleTranscriptionCustom.tr,
    _TranscriptionEngine.openAi => LocaleKeys.subtitleTranscriptionOpenAi.tr,
  };

  static String _defaultModelPath(String model) {
    final home = Platform.environment['HOME'] ?? Directory.current.path;
    return path.join(
      home,
      '.cache',
      'whisper.cpp',
      'models',
      'ggml-$model.bin',
    );
  }

  static String? _modelVariantFromPath(String modelPath) {
    final match = RegExp(
      r'^ggml-(.+)\.bin$',
      caseSensitive: false,
    ).firstMatch(path.basename(modelPath));
    return _validModelVariant(match?.group(1));
  }

  static String? _validModelVariant(String? value) =>
      SubtitleTranscriptionService.whisperModelVariants.contains(value)
      ? value
      : null;

  static String? _validLanguage(String? value) =>
      SubtitleTranscriptionService.whisperLanguages.any(
        (language) => language.code == value,
      )
      ? value
      : null;

  Future<void> _startRealtime() async {
    setState(() => _working = true);
    try {
      final mediaPath = _currentLocalMediaPath();
      if (mediaPath != null) {
        final streams = await _service.listAudioStreams(mediaPath: mediaPath);
        if (_audioStreamIndex >= streams.length) {
          throw const FormatException(
            'The selected audio stream is unavailable in the current media.',
          );
        }
      }
      await _saveSettings();
      await LiveSubtitleTranscriptionController.to.start(
        executable: _executableController.text,
        modelPath: _modelController.text,
        language: _language,
        audioStreamIndex: _audioStreamIndex < 0 ? 0 : _audioStreamIndex,
      );
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _stopRealtime() async {
    setState(() => _working = true);
    try {
      final srt = await LiveSubtitleTranscriptionController.to.stop();
      if (srt.trim().isEmpty) {
        throw const FormatException(
          'No subtitle cues were generated during playback.',
        );
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _saveRealtimeSrt() async {
    final srt = LiveSubtitleTranscriptionController.to.completedSrt.value;
    if (srt.trim().isEmpty) return;
    final currentVideo = VideoAndControlController.to.currentVideo.value;
    final location =
        currentVideo?.playbackLocation ??
        currentVideo?.location ??
        _mediaController.text.trim();
    final mediaName = path.basename(location);
    final baseName = mediaName.contains('.')
        ? mediaName.substring(0, mediaName.lastIndexOf('.'))
        : mediaName;
    final savePath = await FilePicker.saveFile(
      fileName: '${baseName.isEmpty ? "subtitles" : baseName}.srt',
      bytes: Uint8List(0),
      type: FileType.custom,
      allowedExtensions: const ['srt'],
    );
    if (savePath == null) return;
    final selectedPath = savePath.toFilePath();
    final normalizedPath = selectedPath.toLowerCase().endsWith('.srt')
        ? selectedPath
        : '$selectedPath.srt';
    try {
      await File(normalizedPath).writeAsString(srt, flush: true);
      if (mounted) {
        RpSnackbar.success(message: LocaleKeys.subtitleTranscriptionSaved.tr);
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    }
  }

  Future<void> _generate() async {
    setState(() => _working = true);
    Directory? temporaryDirectory;
    OpenAiTranscriptionApi? openAiApi;
    try {
      await _saveSettings();
      final mediaPath = _mediaController.text.trim();
      if (mediaPath.isEmpty || !await File(mediaPath).exists()) {
        throw const FormatException('Choose an existing audio or video file.');
      }
      if (_audioStreamIndex >= 0) {
        final streams = await _service.listAudioStreams(mediaPath: mediaPath);
        if (_audioStreamIndex >= streams.length) {
          throw const FormatException(
            'The selected audio stream is unavailable in this file.',
          );
        }
      }
      if (_engine == _TranscriptionEngine.openAi && !_allowRemoteUpload) {
        throw const FormatException(
          'Confirm that you want to send extracted audio to OpenAI.',
        );
      }
      if (_usesWhisperCpp) {
        final modelPath = _modelController.text.trim();
        if (modelPath.isEmpty || !await File(modelPath).exists()) {
          throw const FormatException(
            'Choose an existing whisper.cpp model file.',
          );
        }
        final pathVariant = _modelVariantFromPath(modelPath);
        if (pathVariant != null && pathVariant != _modelVariant) {
          throw const FormatException(
            'The selected model variant does not match the model file.',
          );
        }
        if (RegExp(
              r'\.en(?:\.|$)',
              caseSensitive: false,
            ).hasMatch(path.basename(modelPath)) &&
            _language != 'auto' &&
            _language != 'en') {
          throw const FormatException(
            'English-only Whisper models require English or Auto language.',
          );
        }
      }

      temporaryDirectory = await Directory.systemTemp.createTemp(
        'rein-player-transcription-',
      );
      final audioPath = await _service.extractAudio(
        mediaPath: mediaPath,
        outputPath: '${temporaryDirectory.path}/audio.mp3',
        audioStreamIndex: _audioStreamIndex < 0 ? null : _audioStreamIndex,
      );
      final outputBase = '${temporaryDirectory.path}/transcription';
      final language = _language;
      late final String subtitleContents;
      switch (_engine) {
        case _TranscriptionEngine.whisperCppCpu:
        case _TranscriptionEngine.whisperCppBlas:
        case _TranscriptionEngine.whisperCppVulkan:
        case _TranscriptionEngine.whisperCppCuda:
          subtitleContents = await _service.runWhisperCpp(
            executable: _executableController.text,
            modelPath: _modelController.text,
            audioPath: audioPath,
            outputBase: outputBase,
            language: language,
          );
          break;
        case _TranscriptionEngine.customCli:
          subtitleContents = await _service.runCustomCli(
            executable: _executableController.text,
            argumentTemplate: _argumentsController.text,
            audioPath: audioPath,
            outputBase: outputBase,
            modelPath: _modelController.text,
            language: language,
          );
          break;
        case _TranscriptionEngine.openAi:
          openAiApi = OpenAiTranscriptionApi(apiKey: _apiKeyController.text);
          subtitleContents = await openAiApi.transcribe(
            audioPath: audioPath,
            language: language,
          );
          break;
      }

      final document = SubtitleDocument.parse(
        subtitleContents,
        format: SubtitleDocumentFormat.srt,
      );
      if (document.cues.isEmpty) {
        throw const FormatException('No subtitle cues were generated.');
      }
      final mediaName = mediaPath.split('/').last;
      final baseName = mediaName.contains('.')
          ? mediaName.substring(0, mediaName.lastIndexOf('.'))
          : mediaName;
      final savePath = await FilePicker.saveFile(
        fileName: '$baseName.srt',
        bytes: Uint8List(0),
        type: FileType.custom,
        allowedExtensions: const ['srt'],
      );
      if (savePath == null) return;
      final selectedPath = savePath.toFilePath();
      final normalizedPath = selectedPath.toLowerCase().endsWith('.srt')
          ? selectedPath
          : '$selectedPath.srt';
      await File(normalizedPath)
          .writeAsString(document.serialize(), flush: true);
      if (SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv) {
        await SubtitleController.to.loadSubtitleFromPath(normalizedPath);
      }
      if (mounted) {
        RpSnackbar.success(message: LocaleKeys.subtitleTranscriptionSaved.tr);
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      openAiApi?.close();
      if (temporaryDirectory != null) {
        try {
          if (await temporaryDirectory.exists()) {
            await temporaryDirectory.delete(recursive: true);
          }
        } catch (error) {
          if (mounted) _showFailure(error);
        }
      }
      if (mounted) setState(() => _working = false);
    }
  }

  void _showFailure(Object error) {
    RpSnackbar.error(
      message: LocaleKeys.subtitleTranscriptionFailed.trParams({
        'error': error.toString(),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final visibleAudioStreamIndex =
        _audioStreams.any((stream) => stream.audioIndex == _audioStreamIndex)
        ? _audioStreamIndex
        : -1;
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
                        LocaleKeys.subtitleTranscriptionTitle.tr,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: RpColors.white),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _mediaController,
                        onChanged: (_) {
                          setState(() {
                            _audioStreams = const [];
                            _audioStreamIndex = -1;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: LocaleKeys.subtitleTranscriptionMedia.tr,
                          suffixIcon: IconButton(
                            onPressed: _working ? null : _chooseMedia,
                            icon: const Icon(Icons.folder_open),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: visibleAudioStreamIndex,
                              decoration: InputDecoration(
                                labelText:
                                    LocaleKeys.subtitleTranscriptionAudio.tr,
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: -1,
                                  child: Text(
                                    LocaleKeys
                                        .subtitleTranscriptionAudioAutomatic
                                        .tr,
                                  ),
                                ),
                                for (final stream in _audioStreams)
                                  DropdownMenuItem(
                                    value: stream.audioIndex,
                                    child: Text(
                                      _audioStreamLabel(stream),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: _working
                                  ? null
                                  : (value) {
                                      if (value != null) {
                                        setState(
                                          () => _audioStreamIndex = value,
                                        );
                                      }
                                    },
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip:
                                LocaleKeys.subtitleTranscriptionInspectAudio.tr,
                            onPressed: _working ? null : _inspectAudioStreams,
                            icon: const Icon(Icons.search),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<_TranscriptionEngine>(
                        initialValue: _engine,
                        decoration: InputDecoration(
                          labelText: LocaleKeys.subtitleTranscriptionEngine.tr,
                        ),
                        items: [
                          for (final engine in [
                            _TranscriptionEngine.whisperCppCpu,
                            _TranscriptionEngine.whisperCppBlas,
                            _TranscriptionEngine.whisperCppVulkan,
                            _TranscriptionEngine.whisperCppCuda,
                          ])
                            DropdownMenuItem(
                              value: engine,
                              child: Text(_engineLabelFor(engine)),
                            ),
                          DropdownMenuItem(
                            value: _TranscriptionEngine.customCli,
                            child: Text(
                              LocaleKeys.subtitleTranscriptionCustom.tr,
                            ),
                          ),
                          DropdownMenuItem(
                            value: _TranscriptionEngine.openAi,
                            child: Text(
                              LocaleKeys.subtitleTranscriptionOpenAi.tr,
                            ),
                          ),
                        ],
                        onChanged: _working
                            ? null
                            : (engine) {
                                if (engine != null) {
                                  _selectEngine(engine);
                                }
                              },
                      ),
                      if (_usesWhisperCpp)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            LocaleKeys.subtitleTranscriptionBackendHelp.tr,
                            style: const TextStyle(
                              color: RpColors.white_300,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      if (_engine != _TranscriptionEngine.openAi) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _executableController,
                          onChanged: (executable) {
                            _engineExecutables[_engine.name] = executable;
                          },
                          decoration: InputDecoration(
                            labelText:
                                LocaleKeys.subtitleTranscriptionExecutable.tr,
                          ),
                        ),
                        if (_usesWhisperCpp) ...[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _modelVariant,
                            decoration: InputDecoration(
                              labelText: LocaleKeys
                                  .subtitleTranscriptionModelVariant
                                  .tr,
                              helperText:
                                  LocaleKeys.subtitleTranscriptionModelHelp.tr,
                            ),
                            items: [
                              for (final model
                                  in SubtitleTranscriptionService
                                      .whisperModelVariants)
                                DropdownMenuItem(
                                  value: model,
                                  child: Text(model),
                                ),
                            ],
                            onChanged: _working ? null : _changeModelVariant,
                          ),
                        ],
                        TextField(
                          controller: _modelController,
                          onChanged: (modelPath) {
                            final variant = _modelVariantFromPath(modelPath);
                            if (variant != null && variant != _modelVariant) {
                              setState(() => _modelVariant = variant);
                            }
                          },
                          decoration: InputDecoration(
                            labelText: LocaleKeys.subtitleTranscriptionModel.tr,
                            suffixIcon: _usesWhisperCpp
                                ? IconButton(
                                    onPressed: _working
                                        ? null
                                        : _chooseModelFile,
                                    icon: const Icon(Icons.folder_open),
                                  )
                                : null,
                          ),
                        ),
                        if (_engine == _TranscriptionEngine.customCli)
                          TextField(
                            controller: _argumentsController,
                            minLines: 3,
                            maxLines: 6,
                            decoration: InputDecoration(
                              labelText:
                                  LocaleKeys.subtitleTranscriptionArguments.tr,
                              helperText: LocaleKeys
                                  .subtitleTranscriptionArgumentsHelp
                                  .tr,
                            ),
                          ),
                      ],
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _language,
                        decoration: InputDecoration(
                          labelText:
                              LocaleKeys.subtitleTranscriptionLanguage.tr,
                        ),
                        items: [
                          for (final language
                              in SubtitleTranscriptionService.whisperLanguages)
                            DropdownMenuItem(
                              value: language.code,
                              child: Text(language.name),
                            ),
                        ],
                        onChanged: _working
                            ? null
                            : (language) {
                                if (language != null) {
                                  setState(() => _language = language);
                                }
                              },
                      ),
                      if (_engine == _TranscriptionEngine.openAi) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _apiKeyController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText:
                                LocaleKeys.subtitleTranscriptionApiKey.tr,
                          ),
                        ),
                        CheckboxListTile(
                          value: _allowRemoteUpload,
                          onChanged: _working
                              ? null
                              : (value) => setState(
                                  () => _allowRemoteUpload = value ?? false,
                                ),
                          title: Text(
                            LocaleKeys.subtitleTranscriptionRemoteConsent.tr,
                            style: const TextStyle(color: RpColors.white_300),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _working ? null : _generate,
                        icon: _working
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.graphic_eq),
                        label: Text(
                          LocaleKeys.subtitleTranscriptionGenerate.tr,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Obx(() {
                        final liveController =
                            LiveSubtitleTranscriptionController.to;
                        final active = liveController.isActive.value;
                        final srt = liveController.completedSrt.value;
                        if (!_usesWhisperCpp && !active && srt.trim().isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              LocaleKeys.subtitleTranscriptionRealtimeHelp.tr,
                              style: const TextStyle(
                                color: RpColors.white_300,
                                fontSize: 12,
                              ),
                            ),
                            if (liveController.status.value.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  liveController.status.value,
                                  style: const TextStyle(
                                    color: RpColors.white_300,
                                  ),
                                ),
                              ),
                            if (active)
                              OutlinedButton.icon(
                                onPressed: _working ? null : _stopRealtime,
                                icon: const Icon(Icons.stop),
                                label: Text(
                                  LocaleKeys
                                      .subtitleTranscriptionRealtimeStop
                                      .tr,
                                ),
                              )
                            else if (_usesWhisperCpp)
                              OutlinedButton.icon(
                                onPressed: _working ? null : _startRealtime,
                                icon: const Icon(Icons.graphic_eq),
                                label: Text(
                                  LocaleKeys
                                      .subtitleTranscriptionRealtimeStart
                                      .tr,
                                ),
                              ),
                            if (!active && srt.trim().isNotEmpty)
                              TextButton.icon(
                                onPressed: _working ? null : _saveRealtimeSrt,
                                icon: const Icon(Icons.save_alt),
                                label: Text(
                                  LocaleKeys
                                      .subtitleTranscriptionRealtimeSave
                                      .tr,
                                ),
                              ),
                          ],
                        );
                      }),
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
}
