import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class VideoSdrLuminanceDialog extends StatefulWidget {
  const VideoSdrLuminanceDialog({required this.luminanceNits, super.key});

  final int luminanceNits;

  @override
  State<VideoSdrLuminanceDialog> createState() =>
      _VideoSdrLuminanceDialogState();
}

class _VideoSdrLuminanceDialogState extends State<VideoSdrLuminanceDialog> {
  late int _luminanceNits = widget.luminanceNits;

  void _save() => Get.back<int>(result: _luminanceNits);

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(LocaleKeys.menuSdrLuminance.tr),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$_luminanceNits nits'),
          Slider(
            value: _luminanceNits.toDouble(),
            min: Settings.minVideoSdrLuminanceNits.toDouble(),
            max: Settings.maxVideoSdrLuminanceNits.toDouble(),
            divisions:
                (Settings.maxVideoSdrLuminanceNits -
                    Settings.minVideoSdrLuminanceNits) ~/
                5,
            label: '$_luminanceNits nits',
            onChanged: (value) =>
                setState(() => _luminanceNits = (value / 5).round() * 5),
          ),
          Text(LocaleKeys.menuSdrLuminanceHelp.tr),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Get.back(),
        child: Text(LocaleKeys.cancel.tr),
      ),
      FilledButton(onPressed: _save, child: Text(LocaleKeys.save.tr)),
    ],
  );
}
