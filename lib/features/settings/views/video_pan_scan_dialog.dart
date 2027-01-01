import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

typedef VideoPanScanValues = ({double zoom, double panX, double panY});

class VideoPanScanDialog extends StatefulWidget {
  const VideoPanScanDialog({
    required this.zoom,
    required this.panX,
    required this.panY,
    super.key,
  });

  final double zoom;
  final double panX;
  final double panY;

  @override
  State<VideoPanScanDialog> createState() => _VideoPanScanDialogState();
}

class _VideoPanScanDialogState extends State<VideoPanScanDialog> {
  late double _zoom = widget.zoom;
  late double _panX = widget.panX;
  late double _panY = widget.panY;

  Widget _slider({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label: ${value.toStringAsFixed(2)}'),
      Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    ],
  );

  void _save() {
    Get.back<VideoPanScanValues>(
      result: (zoom: _zoom, panX: _panX, panY: _panY),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(LocaleKeys.menuVideoPanScanTitle.tr),
    content: SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _slider(
            label: LocaleKeys.menuVideoPanScanZoom.tr,
            value: _zoom,
            min: 0,
            max: 1,
            divisions: 20,
            onChanged: (value) => setState(() => _zoom = value),
          ),
          _slider(
            label: LocaleKeys.menuVideoPanScanHorizontal.tr,
            value: _panX,
            min: -1,
            max: 1,
            divisions: 40,
            onChanged: (value) => setState(() => _panX = value),
          ),
          _slider(
            label: LocaleKeys.menuVideoPanScanVertical.tr,
            value: _panY,
            min: -1,
            max: 1,
            divisions: 40,
            onChanged: (value) => setState(() => _panY = value),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => setState(() {
          _zoom = 0;
          _panX = 0;
          _panY = 0;
        }),
        child: Text(LocaleKeys.menuVideoPanScanReset.tr),
      ),
      TextButton(
        onPressed: () => Get.back(),
        child: Text(LocaleKeys.cancel.tr),
      ),
      FilledButton(onPressed: _save, child: Text(LocaleKeys.save.tr)),
    ],
  );
}
