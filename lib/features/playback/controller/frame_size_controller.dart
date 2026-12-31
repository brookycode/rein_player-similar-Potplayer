import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:uuid/uuid.dart';

class FrameSizeController extends GetxController {
  static FrameSizeController get to => Get.find();

  static const _uuid = Uuid();
  static const _scaleStep = 0.1;

  final configuration = FrameSizeConfiguration.defaultValue.obs;

  FrameSizeTransform get transform => configuration.value.transform;
  FrameSizeMargins get margins => configuration.value.margins;
  List<FrameSizePreset> get presets => configuration.value.customPresets;

  List<FrameSizePreset> get allPresets => [
        ...FrameSizePreset.builtIns,
        ...presets,
      ];

  bool get presentationTransformSupported {
    final settings = SettingsController.to.settings;
    return settings.playbackBackend != PlaybackBackendKind.gstreamer ||
        !Get.isRegistered<NativePlaybackBackendController>() ||
        !NativePlaybackBackendController.to.externalVideoSinkActive.value;
  }

  @override
  void onInit() {
    super.onInit();
    syncFromSettings();
  }

  void syncFromSettings() {
    configuration.value = SettingsController.to.settings.frameSizeConfiguration;
  }

  Future<void> zoomIn() => _updateTransform(
        transform.copyWith(
          scaleX: _roundedScale(transform.scaleX * 1.1),
          scaleY: _roundedScale(transform.scaleY * 1.1),
        ),
      );

  Future<void> zoomOut() => _updateTransform(
        transform.copyWith(
          scaleX: _roundedScale(transform.scaleX / 1.1),
          scaleY: _roundedScale(transform.scaleY / 1.1),
        ),
      );

  Future<void> stretchHorizontal() => _updateTransform(
        transform.copyWith(
            scaleX: _roundedScale(transform.scaleX + _scaleStep)),
      );

  Future<void> compressHorizontal() => _updateTransform(
        transform.copyWith(
            scaleX: _roundedScale(transform.scaleX - _scaleStep)),
      );

  Future<void> stretchVertical() => _updateTransform(
        transform.copyWith(
            scaleY: _roundedScale(transform.scaleY + _scaleStep)),
      );

  Future<void> compressVertical() => _updateTransform(
        transform.copyWith(
            scaleY: _roundedScale(transform.scaleY - _scaleStep)),
      );

  Future<void> moveBy({required double dx, required double dy}) =>
      _updateTransform(
        transform.copyWith(
          positionX: _roundedPosition(transform.positionX + dx),
          positionY: _roundedPosition(transform.positionY + dy),
        ),
      );

  Future<void> resetSize() => _updateTransform(
        transform.copyWith(scaleX: 1, scaleY: 1),
      );

  Future<void> resetPosition() => _updateTransform(
        transform.copyWith(positionX: 0, positionY: 0),
      );

  Future<void> applyPreset(FrameSizePreset preset) =>
      _updateTransform(preset.transform);

  Future<void> cyclePresets() async {
    final available = allPresets;
    if (available.isEmpty) return;
    final currentIndex =
        available.indexWhere((preset) => preset.transform == transform);
    final nextIndex = (currentIndex + 1) % available.length;
    await applyPreset(available[nextIndex]);
  }

  Future<bool> saveCurrentAsPreset(String name) async {
    final normalizedName = name.trim();
    if (!_isValidPresetName(normalizedName) ||
        allPresets.any(
          (preset) => preset.name.toLowerCase() == normalizedName.toLowerCase(),
        ) ||
        presets.length >= FrameSizeConfiguration.maxPresets) {
      RpSnackbar.warning(message: LocaleKeys.frameSizePresetNameInvalid.tr);
      return false;
    }
    final preset = FrameSizePreset(
      id: _uuid.v4(),
      name: normalizedName,
      transform: transform,
    );
    return _updateConfiguration(
      configuration.value.copyWith(
        customPresets: [...presets, preset],
      ),
    );
  }

  Future<bool> renamePreset(FrameSizePreset preset, String name) async {
    final normalizedName = name.trim();
    if (preset.isBuiltIn ||
        !_isValidPresetName(normalizedName) ||
        allPresets.any(
          (existing) =>
              existing.id != preset.id &&
              existing.name.toLowerCase() == normalizedName.toLowerCase(),
        )) {
      RpSnackbar.warning(message: LocaleKeys.frameSizePresetNameInvalid.tr);
      return false;
    }
    return _replacePreset(
      preset.id,
      FrameSizePreset(
        id: preset.id,
        name: normalizedName,
        transform: preset.transform,
      ),
    );
  }

  Future<bool> updatePresetFromCurrent(FrameSizePreset preset) {
    if (preset.isBuiltIn) return Future.value(false);
    return _replacePreset(
      preset.id,
      FrameSizePreset(
        id: preset.id,
        name: preset.name,
        transform: transform,
      ),
    );
  }

  Future<bool> deletePreset(FrameSizePreset preset) async {
    if (preset.isBuiltIn) return false;
    return _updateConfiguration(
      configuration.value.copyWith(
        customPresets:
            presets.where((existing) => existing.id != preset.id).toList(),
      ),
    );
  }

  Future<bool> movePreset(FrameSizePreset preset, int offset) async {
    final index = presets.indexWhere((existing) => existing.id == preset.id);
    final destination = index + offset;
    if (index < 0 || destination < 0 || destination >= presets.length) {
      return false;
    }
    final reordered = [...presets];
    final moved = reordered.removeAt(index);
    reordered.insert(destination, moved);
    return _updateConfiguration(
      configuration.value.copyWith(customPresets: reordered),
    );
  }

  Future<bool> updateMargins(FrameSizeMargins nextMargins) async {
    final validated = FrameSizeMargins.tryFromJson(nextMargins.toJson());
    if (validated == null) {
      RpSnackbar.error(message: LocaleKeys.frameSizeMarginsInvalid.tr);
      return false;
    }
    return _updateConfiguration(
      configuration.value.copyWith(margins: validated),
    );
  }

  Future<void> setMarginsOnlyInFullscreen(bool enabled) async {
    await _updateConfiguration(
      configuration.value.copyWith(marginsOnlyInFullscreen: enabled),
    );
  }

  Future<void> setRememberSizePosition(bool enabled) async {
    await _updateConfiguration(
      configuration.value.copyWith(rememberSizePosition: enabled),
    );
  }

  Future<void> setRememberMargins(bool enabled) async {
    await _updateConfiguration(
      configuration.value.copyWith(rememberMargins: enabled),
    );
  }

  FrameSizeMargins effectiveMargins({required bool fullscreen}) {
    if (configuration.value.marginsOnlyInFullscreen && !fullscreen) {
      return FrameSizeMargins.defaultValue;
    }
    return margins;
  }

  Future<void> _updateTransform(FrameSizeTransform nextTransform) async {
    if (!presentationTransformSupported) {
      RpSnackbar.warning(
        message: LocaleKeys.frameSizeExternalSinkWarning.tr,
      );
      return;
    }
    final validated = FrameSizeTransform.tryFromJson(nextTransform.toJson());
    if (validated == null) {
      RpSnackbar.error(message: LocaleKeys.frameSizeTransformInvalid.tr);
      return;
    }
    await _updateConfiguration(
      configuration.value.copyWith(transform: validated),
    );
  }

  Future<bool> _replacePreset(String id, FrameSizePreset replacement) {
    final nextPresets = [
      for (final preset in presets)
        if (preset.id == id) replacement else preset,
    ];
    if (nextPresets.length == presets.length) {
      return Future.value(false);
    }
    return _updateConfiguration(
      configuration.value.copyWith(customPresets: nextPresets),
    );
  }

  Future<bool> _updateConfiguration(
    FrameSizeConfiguration nextConfiguration,
  ) async {
    final validated =
        FrameSizeConfiguration.fromJson(nextConfiguration.toJson());
    try {
      await SettingsController.to.updateFrameSizeConfiguration(validated);
      configuration.value = validated;
      return true;
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.frameSizeSaveFailed.trParams({
          'error': error.toString(),
        }),
      );
      return false;
    }
  }

  bool _isValidPresetName(String name) =>
      name.isNotEmpty &&
      name.length <= FrameSizePreset.maxNameLength &&
      !name.contains(RegExp(r'[\r\n]'));

  double _roundedScale(double value) => math.min(
        FrameSizeTransform.maxScale,
        math.max(
          FrameSizeTransform.minScale,
          double.parse(value.toStringAsFixed(2)),
        ),
      );

  double _roundedPosition(double value) => math.min(
        FrameSizeTransform.maxPosition,
        math.max(
          FrameSizeTransform.minPosition,
          double.parse(value.toStringAsFixed(2)),
        ),
      );
}
