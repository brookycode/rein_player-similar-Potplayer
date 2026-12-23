import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/subtitles/real_time_whisper_service.dart';
import 'package:rein_player/features/subtitles/whisper_subtitle_service.dart';

class RealTimeWhisperDialog extends StatefulWidget {
  final String mediaLocation;
  final ValueChanged<String> onGenerated;

  const RealTimeWhisperDialog({
    super.key,
    required this.mediaLocation,
    required this.onGenerated,
  });

  @override
  State<RealTimeWhisperDialog> createState() => _RealTimeWhisperDialogState();
}

class _RealTimeWhisperDialogState extends State<RealTimeWhisperDialog> {
  String model = 'tiny';
  String backend = 'cpu';
  int chunkSeconds = 30;
  final languageController = TextEditingController(text: 'auto');
  bool running = false;
  String status = '';
  String error = '';

  @override
  void dispose() {
    languageController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() {
      running = true;
      status = 'Splitting audio and transcribing chunks...';
      error = '';
    });
    try {
      final subtitle = await RealTimeWhisperService().transcribeInChunks(
        mediaLocation: widget.mediaLocation,
        model: model,
        language: languageController.text.trim(),
        backend: backend,
        chunkDuration: Duration(seconds: chunkSeconds),
      );
      if (!mounted) return;
      widget.onGenerated(subtitle);
      Get.back();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        running = false;
        status = '';
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create subtitles in real-time chunks'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: backend,
              items: const [
                DropdownMenuItem(
                  value: 'cpu',
                  child: Text('CPU'),
                ),
                DropdownMenuItem(
                  value: 'blas',
                  child: Text('CPU + BLAS'),
                ),
                DropdownMenuItem(
                  value: 'cuda',
                  child: Text('CUDA'),
                ),
              ],
              onChanged: running
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => backend = value);
                      }
                    },
              decoration: const InputDecoration(labelText: 'Backend'),
            ),
            DropdownButtonFormField<String>(
              value: model,
              items: [
                for (final item in WhisperSubtitleService.models)
                  DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ),
              ],
              onChanged: running
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => model = value);
                      }
                    },
              decoration: const InputDecoration(labelText: 'Whisper model'),
            ),
            TextField(
              controller: languageController,
              enabled: !running,
              decoration: const InputDecoration(
                labelText: 'Language (auto or ISO code)',
              ),
            ),
            Text(
              'Chunk length: $chunkSeconds seconds',
            ),
            Slider(
              value: chunkSeconds.toDouble(),
              min: 10,
              max: 60,
              divisions: 10,
              onChanged: running
                  ? null
                  : (value) {
                      setState(() => chunkSeconds = value.round());
                    },
            ),
            if (running) ...[
              const SizedBox(height: 12),
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(status),
            ],
            if (error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(error, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: running ? null : () => Get.back(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: running ? null : _generate,
          child: const Text('Generate'),
        ),
      ],
    );
  }
}
