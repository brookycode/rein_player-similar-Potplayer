import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_dialog.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';

class MpvCustomFilterDialog extends StatefulWidget {
  const MpvCustomFilterDialog({
    super.key,
    required this.isAudio,
  });

  final bool isAudio;

  static Future<void> show({required bool isAudio}) async {
    await RpDialog.show<void>(
      context: Get.context!,
      title: isAudio ? 'Custom mpv audio filter' : 'Custom mpv video filter',
      maxWidth: 620,
      content: MpvCustomFilterDialog(isAudio: isAudio),
      actions: const [],
    );
  }

  @override
  State<MpvCustomFilterDialog> createState() => _MpvCustomFilterDialogState();
}

class _MpvCustomFilterDialogState extends State<MpvCustomFilterDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final settings = SettingsController.to.settings;
    _controller = TextEditingController(
      text: widget.isAudio
          ? settings.mpvCustomAudioFilter
          : settings.mpvCustomVideoFilter,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend != PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: 'Custom mpv filters require the mpv playback backend.',
      );
      return;
    }
    final filter = _controller.text.trim();
    try {
      await SettingsController.to.updateMpvCustomFilters(
        videoFilter: widget.isAudio ? null : filter,
        audioFilter: widget.isAudio ? filter : null,
        videoFilterEnabled: widget.isAudio ? null : true,
        audioFilterEnabled: widget.isAudio ? true : null,
      );
      if (widget.isAudio) {
        await VideoProcessingController.to.applyMpvCustomAudioFilter(
          filter,
          enabled: true,
        );
      } else {
        await VideoProcessingController.to.applyMpvCustomVideoFilter(
          filter,
          enabled: true,
        );
      }
      Get.back();
    } on ArgumentError catch (error) {
      RpSnackbar.error(message: error.message?.toString() ?? error.toString());
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply custom mpv filter: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Enter one mpv/libavfilter graph line. The app adds lavfi=[...] '
          'automatically unless the text already starts with lavfi=[.',
          style: TextStyle(color: RpColors.white_300),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          maxLines: 4,
          maxLength: Settings.maxMpvCustomFilterLength,
          style: const TextStyle(
            color: RpColors.white,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            hintText: widget.isAudio
                ? 'Example: aformat=sample_rates=48000'
                : 'Example: bwdif=mode=send_field',
            hintStyle: const TextStyle(color: RpColors.white_300),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: Get.back,
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: _save,
              child: const Text('Apply'),
            ),
          ],
        ),
      ],
    );
  }
}
