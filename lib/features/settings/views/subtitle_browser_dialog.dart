import 'dart:io';
import 'dart:math' as math;

import 'package:rein_player/core/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/subtitle_cue_browser.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class SubtitleBrowserDialog extends StatefulWidget {
  const SubtitleBrowserDialog({super.key});

  @override
  State<SubtitleBrowserDialog> createState() => _SubtitleBrowserDialogState();
}

class _SubtitleBrowserDialogState extends State<SubtitleBrowserDialog> {
  final _searchController = TextEditingController();
  SubtitleDocument? _document;
  String? _filePath;
  String _searchQuery = '';
  int _previewCueIndex = -1;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openSubtitle() async {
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
        _previewCueIndex = -1;
        _searchController.clear();
        _searchQuery = '';
      });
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

  Future<void> _seekToCue(SubtitleCue cue, int cueIndex) async {
    setState(() => _previewCueIndex = cueIndex);
    try {
      await ControlsController.to.seekTo(
        Duration(milliseconds: cue.startMilliseconds),
      );
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.subtitleOperationFailed.trParams({
            'error': error.toString(),
          }),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final width = math.min(screenSize.width * 0.9, 820.0);
    final height = math.min(screenSize.height * 0.86, 680.0);
    final document = _document;
    final cues = document?.cues ?? const <SubtitleCue>[];
    final filteredIndexes = List<int>.generate(cues.length, (index) => index)
        .where((index) {
          if (_searchQuery.isEmpty) return true;
          final cue = cues[index];
          return cue.text.toLowerCase().contains(_searchQuery) ||
              formatSubtitleCueTimestamp(cue.startMilliseconds)
                  .contains(_searchQuery);
        })
        .toList();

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
                      LocaleKeys.subtitleBrowserTitle.tr,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: RpColors.white),
                    ),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.close.tr,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: RpColors.white),
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _openSubtitle,
                    icon: const Icon(Icons.folder_open),
                    label: Text(LocaleKeys.subtitleBrowserOpen.tr),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      enabled: document != null,
                      style: const TextStyle(color: RpColors.white),
                      decoration: InputDecoration(
                        hintText: LocaleKeys.subtitleBrowserSearch.tr,
                        filled: true,
                        fillColor: RpColors.gray_800,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (value) => setState(() {
                        _searchQuery = value.trim().toLowerCase();
                      }),
                    ),
                  ),
                ],
              ),
              if (_filePath != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _filePath!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    LocaleKeys.subtitleBrowserHelp.tr,
                    style: const TextStyle(
                      color: RpColors.white_300,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const Divider(color: RpColors.gray_800),
              Expanded(
                child: document == null
                    ? Center(
                        child: Text(
                          LocaleKeys.subtitleBrowserNoFile.tr,
                          style: const TextStyle(color: RpColors.white_300),
                        ),
                      )
                    : Obx(() {
                        final position =
                            ControlsController.to.videoPosition.value;
                        final activeIndex = position == null
                            ? -1
                            : activeSubtitleCueIndex(
                                cues,
                                position.inMilliseconds,
                              );
                        if (filteredIndexes.isEmpty) {
                          return Center(
                            child: Text(
                              LocaleKeys.subtitleEditorNoCues.tr,
                              style: const TextStyle(color: RpColors.white_300),
                            ),
                          );
                        }
                        return ListView.builder(
                          itemCount: filteredIndexes.length,
                          itemBuilder: (context, rowIndex) {
                            final cueIndex = filteredIndexes[rowIndex];
                            final cue = cues[cueIndex];
                            final isActive = cueIndex == activeIndex;
                            return ListTile(
                              dense: true,
                              selected:
                                  isActive || cueIndex == _previewCueIndex,
                              selectedTileColor: RpColors.gray_800,
                              leading: Text(
                                '${cueIndex + 1}',
                                style: const TextStyle(
                                  color: RpColors.white_300,
                                ),
                              ),
                              title: Text(
                                cue.text.replaceAll('\n', ' '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: RpColors.white),
                              ),
                              subtitle: Text(
                                '${formatSubtitleCueTimestamp(cue.startMilliseconds)}'
                                ' - '
                                '${formatSubtitleCueTimestamp(cue.endMilliseconds)}',
                                style: const TextStyle(
                                  color: RpColors.white_300,
                                ),
                              ),
                              trailing: isActive
                                  ? const Icon(
                                      Icons.play_arrow,
                                      color: RpColors.accent,
                                    )
                                  : null,
                              onTap: () => _seekToCue(cue, cueIndex),
                            );
                          },
                        );
                      }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
