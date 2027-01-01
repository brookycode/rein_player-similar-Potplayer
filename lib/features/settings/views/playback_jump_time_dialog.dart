import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_jump_policy.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class PlaybackJumpTimeDialog extends StatefulWidget {
  const PlaybackJumpTimeDialog({super.key});

  static Future<void> show() async {
    final target = await Get.dialog<Duration>(const PlaybackJumpTimeDialog());
    if (target != null) {
      await ControlsController.to.jumpToPosition(target);
    }
  }

  @override
  State<PlaybackJumpTimeDialog> createState() => _PlaybackJumpTimeDialogState();
}

class _PlaybackJumpTimeDialogState extends State<PlaybackJumpTimeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _timeController = TextEditingController();

  @override
  void dispose() {
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: RpColors.gray_900,
      title: Text(
        LocaleKeys.playbackJumpToTimeTitle.tr,
        style: const TextStyle(color: RpColors.white),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _timeController,
          autofocus: true,
          keyboardType: TextInputType.text,
          style: const TextStyle(color: RpColors.white),
          decoration: InputDecoration(
            labelText: LocaleKeys.playbackJumpTimeLabel.tr,
            hintText: '00:00:00',
          ),
          validator: (value) => parsePlaybackJumpTime(value ?? '') == null
              ? LocaleKeys.playbackJumpTimeInvalid.tr
              : null,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: Get.back, child: Text(LocaleKeys.cancel.tr)),
        FilledButton(
          onPressed: _submit,
          child: Text(LocaleKeys.playbackJumpToTime.tr),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final target = parsePlaybackJumpTime(_timeController.text);
    if (target != null) Get.back(result: target);
  }
}
