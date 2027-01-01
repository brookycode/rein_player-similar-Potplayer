import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

typedef VideoCropMarginValues = ({int left, int right, int top, int bottom});

class VideoCropMarginsDialog extends StatefulWidget {
  const VideoCropMarginsDialog({
    required this.left,
    required this.right,
    required this.top,
    required this.bottom,
    super.key,
  });

  final int left;
  final int right;
  final int top;
  final int bottom;

  @override
  State<VideoCropMarginsDialog> createState() => _VideoCropMarginsDialogState();
}

class _VideoCropMarginsDialogState extends State<VideoCropMarginsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _leftController = TextEditingController(text: '${widget.left}');
  late final _rightController = TextEditingController(text: '${widget.right}');
  late final _topController = TextEditingController(text: '${widget.top}');
  late final _bottomController = TextEditingController(
    text: '${widget.bottom}',
  );

  @override
  void dispose() {
    _leftController.dispose();
    _rightController.dispose();
    _topController.dispose();
    _bottomController.dispose();
    super.dispose();
  }

  String? _validateMargin(String? text) {
    final value = int.tryParse(text ?? '');
    if (value == null || value < 0 || value > 4096) {
      return LocaleKeys.menuVideoCropMarginsInvalid.tr;
    }
    return null;
  }

  Widget _marginField(String label, TextEditingController controller) {
    return SizedBox(
      width: 130,
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label),
        validator: _validateMargin,
      ),
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() != true) return;
    Get.back<VideoCropMarginValues>(
      result: (
        left: int.parse(_leftController.text),
        right: int.parse(_rightController.text),
        top: int.parse(_topController.text),
        bottom: int.parse(_bottomController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(LocaleKeys.menuVideoCropMarginsTitle.tr),
    content: Form(
      key: _formKey,
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          _marginField(LocaleKeys.menuVideoCropLeft.tr, _leftController),
          _marginField(LocaleKeys.menuVideoCropRight.tr, _rightController),
          _marginField(LocaleKeys.menuVideoCropTop.tr, _topController),
          _marginField(LocaleKeys.menuVideoCropBottom.tr, _bottomController),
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
