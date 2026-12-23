import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/subtitles/subtitle_provider_api_service.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

class SubtitleProviderApiDialog extends StatefulWidget {
  final String title;
  final String mediaLocation;
  final ValueChanged<String> onDownloaded;

  const SubtitleProviderApiDialog({
    super.key,
    required this.title,
    required this.mediaLocation,
    required this.onDownloaded,
  });

  @override
  State<SubtitleProviderApiDialog> createState() =>
      _SubtitleProviderApiDialogState();
}

class _SubtitleProviderApiDialogState extends State<SubtitleProviderApiDialog> {
  final storage = RpLocalStorage();
  final apiKeyController = TextEditingController();
  final endpointController = TextEditingController(
    text: 'https://api.opensubtitles.com/api/v1',
  );
  final languageController = TextEditingController(text: 'en');
  final titleController = TextEditingController();
  bool loading = false;
  String error = '';
  List<SubtitleProviderSearchResult> results = [];

  @override
  void initState() {
    super.initState();
    titleController.text = widget.title;
    apiKeyController.text = storage.readData<String>(
          RpKeysConstants.subtitleProviderApiKey,
        ) ??
        '';
    endpointController.text = storage.readData<String>(
          RpKeysConstants.subtitleProviderEndpointKey,
        ) ??
        endpointController.text;
  }

  @override
  void dispose() {
    apiKeyController.dispose();
    endpointController.dispose();
    languageController.dispose();
    titleController.dispose();
    super.dispose();
  }

  SubtitleProviderApiConfig get config => SubtitleProviderApiConfig(
        provider: SubtitleProviderApi.openSubtitles,
        apiKey: apiKeyController.text.trim(),
        endpoint: endpointController.text.trim(),
      );

  Future<void> _saveConfig() async {
    await storage.saveData(
      RpKeysConstants.subtitleProviderApiKey,
      apiKeyController.text.trim(),
    );
    await storage.saveData(
      RpKeysConstants.subtitleProviderEndpointKey,
      endpointController.text.trim(),
    );
  }

  Future<void> _search() async {
    setState(() {
      loading = true;
      error = '';
      results = [];
    });
    await _saveConfig();
    try {
      final found = await SubtitleProviderApiService().search(
        title: titleController.text.trim(),
        language: languageController.text.trim(),
        config: config,
      );
      if (!mounted) return;
      setState(() {
        results = found;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _download(
    SubtitleProviderSearchResult result,
  ) async {
    setState(() {
      loading = true;
      error = '';
    });
    await _saveConfig();
    try {
      final content = await SubtitleProviderApiService().download(
        fileId: result.id,
        config: config,
      );
      widget.onDownloaded(content);
      if (!mounted) return;
      Get.back();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _upload() async {
    await _saveConfig();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    setState(() {
      loading = true;
      error = '';
    });
    try {
      await SubtitleProviderApiService().upload(
        subtitlePath: result.files.single.path!,
        movieHash: '',
        movieName: titleController.text.trim(),
        language: languageController.text.trim(),
        config: config,
      );
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'Upload request completed';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('OpenSubtitles API'),
      content: SizedBox(
        width: 620,
        height: 520,
        child: Column(
          children: [
            TextField(
              controller: apiKeyController,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'OpenSubtitles API key'),
            ),
            TextField(
              controller: endpointController,
              decoration: const InputDecoration(labelText: 'API endpoint'),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: languageController,
                    decoration: const InputDecoration(labelText: 'Language'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (loading) const LinearProgressIndicator(),
            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final result = results[index];
                  return ListTile(
                    title: Text(
                      result.name.isEmpty ? result.fileName : result.name,
                    ),
                    subtitle: Text(
                      '${result.language} - ${result.fileName}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Download',
                      onPressed: loading ? null : () => _download(result),
                      icon: const Icon(Icons.download),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
        OutlinedButton(
          onPressed: loading ? null : _upload,
          child: const Text('Upload'),
        ),
        ElevatedButton(
          onPressed: loading ? null : _search,
          child: const Text('Search'),
        ),
      ],
    );
  }
}
