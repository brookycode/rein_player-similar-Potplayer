import 'dart:io';

class WhisperSubtitleService {
  static const models = <String>[
    'tiny',
    'base',
    'small',
    'medium',
    'large',
    'large-v1',
    'large-v2',
    'large-v3',
    'large-v3-turbo',
  ];

  static String normalizeModel(String model) {
    return model == 'large' ? 'large-v3' : model;
  }

  static Future<Directory> getRuntimeDirectory() async {
    final home = Platform.environment['HOME'] ?? Directory.systemTemp.path;
    final directory = Directory('$home/.local/share/reinplayer/whisper');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<ProcessResult> installRuntime() async {
    final runtime = await getRuntimeDirectory();
    final python = 'python3';
    final venv = Directory('${runtime.path}/.venv');
    if (!await venv.exists()) {
      final create = await Process.run(
        python,
        ['-m', 'venv', venv.path],
      );
      if (create.exitCode != 0) {
        throw ProcessException(
          python,
          const ['-m', 'venv'],
          create.stderr.toString(),
          create.exitCode,
        );
      }
    }

    final pip = '${venv.path}/bin/pip';
    return Process.run(pip, [
      'install',
      '--upgrade',
      'faster-whisper',
    ]);
  }

  Future<ProcessResult> transcribe({
    required String input,
    required String output,
    required String model,
    required String language,
  }) async {
    final runtime = await getRuntimeDirectory();
    final python = '${runtime.path}/.venv/bin/python';
    final scriptCandidates = <String>[
      '${Directory.current.path}/tool/whisper_transcribe.py',
      '/usr/lib/reinplayer/tool/whisper_transcribe.py',
    ];
    final script = scriptCandidates.firstWhere(
      (path) => File(path).existsSync(),
      orElse: () => scriptCandidates.last,
    );
    if (!File(script).existsSync()) {
      throw FileSystemException('Whisper transcription script missing', script);
    }

    return Process.run(python, [
      script,
      '--input',
      input,
      '--output',
      output,
      '--model',
      normalizeModel(model),
      '--language',
      language,
    ]);
  }
}
