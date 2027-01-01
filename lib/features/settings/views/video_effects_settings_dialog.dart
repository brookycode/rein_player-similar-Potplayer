import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

typedef VideoEffectsDialogResult = ({
  List<MpvVideoEffect> effects,
  int strengthPercent,
});

class VideoEffectsSettingsDialog extends StatefulWidget {
  const VideoEffectsSettingsDialog({
    required this.effects,
    required this.strengthPercent,
    super.key,
  });

  final List<MpvVideoEffect> effects;
  final int strengthPercent;

  @override
  State<VideoEffectsSettingsDialog> createState() =>
      _VideoEffectsSettingsDialogState();
}

class _VideoEffectsSettingsDialogState
    extends State<VideoEffectsSettingsDialog> {
  late final Set<MpvVideoEffect> _active = widget.effects.toSet();
  late final List<MpvVideoEffect> _order = [
    ...widget.effects,
    for (final effect in MpvVideoEffect.values)
      if (effect != MpvVideoEffect.none && !widget.effects.contains(effect))
        effect,
  ];
  late int _strengthPercent = widget.strengthPercent;

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final effect = _order.removeAt(oldIndex);
      _order.insert(newIndex, effect);
    });
  }

  void _setEnabled(MpvVideoEffect effect, bool enabled) {
    setState(() {
      if (enabled) {
        _active.add(effect);
      } else {
        _active.remove(effect);
      }
    });
  }

  String _effectName(MpvVideoEffect effect) => switch (effect) {
    MpvVideoEffect.none => LocaleKeys.menuMpvEffectNone.tr,
    MpvVideoEffect.grayscale => LocaleKeys.menuMpvEffectGrayscale.tr,
    MpvVideoEffect.invert => LocaleKeys.menuMpvEffectInvert.tr,
    MpvVideoEffect.sharpen => LocaleKeys.menuMpvEffectSharpen.tr,
    MpvVideoEffect.contrastAdaptiveSharpen => LocaleKeys.menuMpvEffectCas.tr,
    MpvVideoEffect.denoise => LocaleKeys.menuMpvEffectDenoise.tr,
    MpvVideoEffect.deblock => LocaleKeys.menuMpvEffectDeblock.tr,
    MpvVideoEffect.deband => LocaleKeys.menuMpvEffectDeband.tr,
    MpvVideoEffect.soften => LocaleKeys.menuMpvEffectSoften.tr,
    MpvVideoEffect.autoLevels => LocaleKeys.menuMpvEffectAutoLevels.tr,
    MpvVideoEffect.frameDoubler => LocaleKeys.menuMpvEffectFrameDoubler.tr,
  };

  String? _effectHelp(MpvVideoEffect effect) => switch (effect) {
    MpvVideoEffect.contrastAdaptiveSharpen =>
      LocaleKeys.menuMpvEffectCasHelp.tr,
    MpvVideoEffect.frameDoubler => LocaleKeys.menuMpvEffectFrameDoublerHelp.tr,
    _ => null,
  };

  void _apply() {
    Navigator.of(context).pop<VideoEffectsDialogResult>((
      effects: _order.where(_active.contains).toList(),
      strengthPercent: _strengthPercent,
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(LocaleKeys.menuMpvEffectStackTitle.tr),
    content: SizedBox(
      width: 520,
      height: 440,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.menuMpvEffectStackHelp.tr),
          const SizedBox(height: 8),
          Text(
            '${LocaleKeys.menuMpvEffectStrength.tr}: '
            '$_strengthPercent%',
          ),
          Slider(
            value: _strengthPercent.toDouble(),
            min: Settings.minMpvVideoEffectStrengthPercent.toDouble(),
            max: Settings.maxMpvVideoEffectStrengthPercent.toDouble(),
            divisions: Settings.maxMpvVideoEffectStrengthPercent ~/ 10,
            label: '$_strengthPercent%',
            onChanged: (value) =>
                setState(() => _strengthPercent = value.round()),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: _order.length,
              onReorderItem: _reorder,
              itemBuilder: (context, index) {
                final effect = _order[index];
                return CheckboxListTile(
                  key: ValueKey(effect.name),
                  value: _active.contains(effect),
                  title: Text(_effectName(effect)),
                  subtitle: _effectHelp(effect) == null
                      ? null
                      : Text(_effectHelp(effect)!),
                  onChanged: (enabled) => _setEnabled(effect, enabled ?? false),
                  secondary: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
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
      FilledButton(onPressed: _apply, child: Text(LocaleKeys.save.tr)),
    ],
  );
}
