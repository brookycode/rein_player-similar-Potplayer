import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/utils/localization/locale_keys.dart';

class GStreamerShaderStackDialog extends StatefulWidget {
  const GStreamerShaderStackDialog({
    required this.paths,
    required this.titleKey,
    required this.helpKey,
    super.key,
  });

  final List<String> paths;
  final String titleKey;
  final String helpKey;

  @override
  State<GStreamerShaderStackDialog> createState() =>
      _GStreamerShaderStackDialogState();
}

class _GStreamerShaderStackDialogState
    extends State<GStreamerShaderStackDialog> {
  late final List<String> _paths = List.of(widget.paths);

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _paths.removeAt(oldIndex);
      _paths.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titleKey.tr),
    content: SizedBox(
      width: 520,
      height: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.helpKey.tr),
          const SizedBox(height: 12),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: _paths.length,
              onReorderItem: _reorder,
              itemBuilder: (context, index) {
                final shaderPath = _paths[index];
                return ListTile(
                  key: ValueKey(shaderPath),
                  leading: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                  title: Text(path.basename(shaderPath)),
                  subtitle: Text(shaderPath),
                  trailing: IconButton(
                    tooltip: LocaleKeys.menuGStreamerShaderRemove.tr,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _paths.removeAt(index)),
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
        onPressed: () => Navigator.of(context).pop(),
        child: Text(LocaleKeys.cancel.tr),
      ),
      FilledButton(
        onPressed: _paths.isEmpty
            ? null
            : () => Navigator.of(context).pop(List.of(_paths)),
        child: Text(LocaleKeys.save.tr),
      ),
    ],
  );
}
