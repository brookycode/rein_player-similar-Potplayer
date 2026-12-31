import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/helpers/linux_power_source_reader.dart';
import 'package:rein_player/features/settings/helpers/misc_preset_metadata_loader.dart';
import 'package:rein_player/features/settings/models/misc_preset.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class MiscPresetController extends GetxController {
  static MiscPresetController get to => Get.find();

  static const schemaVersion = 1;
  static const maxPresets = 50;

  final RpLocalStorage _storage = RpLocalStorage();
  final MiscPresetMetadataLoader _metadataLoader =
      const MiscPresetMetadataLoader();
  final LinuxPowerSourceReader _powerSourceReader =
      const LinuxPowerSourceReader();
  final RxList<MiscPreset> presets = <MiscPreset>[].obs;
  final RxString activePresetId = ''.obs;
  final RxString loadError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (!Platform.isLinux) return;
    try {
      final stored = _storage.readData<dynamic>(RpKeysConstants.miscPresetsKey);
      if (stored == null) return;
      _restore(stored);
    } on Object catch (error) {
      loadError.value = error.toString();
      presets.clear();
    }
  }

  Future<void> addPreset(String name) async {
    _ensureStorageAvailable();
    final normalizedName = _validatedName(name);
    if (presets.length >= maxPresets) {
      throw StateError('A maximum of $maxPresets presets is supported.');
    }
    _ensureUniqueName(normalizedName);
    final preset = MiscPreset(
      id: _newPresetId(),
      name: normalizedName,
      settings: capturePresetSettings(SettingsController.to.settings),
    );
    await _savePresets([...presets, preset]);
  }

  Future<void> duplicatePreset(String id) async {
    _ensureStorageAvailable();
    if (presets.length >= maxPresets) {
      throw StateError('A maximum of $maxPresets presets is supported.');
    }
    final source = _findPreset(id);
    final copyName = _uniqueCopyName(source.name);
    final copy = MiscPreset(
      id: _newPresetId(),
      name: copyName,
      settings: source.settings,
      autoRule: source.autoRule,
    );
    await _savePresets([...presets, copy]);
  }

  Future<void> renamePreset(String id, String name) async {
    _ensureStorageAvailable();
    final normalizedName = _validatedName(name);
    _ensureUniqueName(normalizedName, exceptId: id);
    final updated = presets
        .map((preset) =>
            preset.id == id ? preset.copyWith(name: normalizedName) : preset)
        .toList();
    await _savePresets(updated);
  }

  Future<void> saveCurrentSettingsToPreset(String id) async {
    _ensureStorageAvailable();
    final snapshot = capturePresetSettings(SettingsController.to.settings);
    final updated = presets
        .map((preset) =>
            preset.id == id ? preset.copyWith(settings: snapshot) : preset)
        .toList();
    if (!updated.any((preset) => preset.id == id)) {
      throw StateError('The selected preset no longer exists.');
    }
    await _savePresets(updated);
  }

  Future<void> deletePreset(String id) async {
    _ensureStorageAvailable();
    final updated = presets.where((preset) => preset.id != id).toList();
    if (updated.length == presets.length) {
      throw StateError('The selected preset no longer exists.');
    }
    await _savePresets(updated);
    if (activePresetId.value == id) activePresetId.value = '';
  }

  Future<void> movePreset(String id, int offset) async {
    _ensureStorageAvailable();
    final currentIndex = presets.indexWhere((preset) => preset.id == id);
    final targetIndex = currentIndex + offset;
    if (currentIndex < 0 || targetIndex < 0 || targetIndex >= presets.length) {
      return;
    }
    final updated = [...presets];
    final preset = updated.removeAt(currentIndex);
    updated.insert(targetIndex, preset);
    await _savePresets(updated);
  }

  Future<void> setAutoRule(String id, MiscPresetRule? rule) async {
    _ensureStorageAvailable();
    if (rule != null) {
      rule = MiscPresetRule.fromJson(rule.toJson());
      if (!rule.hasConditions) rule = null;
    }
    final updated = presets
        .map((preset) => preset.id == id
            ? preset.copyWith(
                autoRule: rule,
                clearAutoRule: rule == null,
              )
            : preset)
        .toList();
    if (!updated.any((preset) => preset.id == id)) {
      throw StateError('The selected preset no longer exists.');
    }
    await _savePresets(updated);
  }

  String exportPreset(String id) {
    _ensureStorageAvailable();
    return MiscPresetTransfer.encode(_findPreset(id));
  }

  Future<MiscPreset> importPreset(String contents) async {
    _ensureStorageAvailable();
    if (presets.length >= maxPresets) {
      throw StateError('A maximum of $maxPresets presets is supported.');
    }
    final preset = MiscPresetTransfer.decode(
      contents,
      id: _newPresetId(),
      currentSettings: SettingsController.to.settings,
    );
    _ensureUniqueName(preset.name);
    await _savePresets([...presets, preset]);
    return preset;
  }

  Future<bool> activatePreset(String id, {bool automatic = false}) async {
    _ensureStorageAvailable();
    final preset = _findPreset(id);
    final changed = await SettingsController.to
        .applyPresetSettingsSnapshot(preset.settings);
    activePresetId.value = preset.id;
    if (changed) {
      final message = automatic
          ? LocaleKeys.miscPresetAutoActivated.trParams({
              'name': preset.name,
            })
          : LocaleKeys.miscPresetActivated.trParams({
              'name': preset.name,
            });
      RpSnackbar.info(message: message);
    }
    update();
    return changed;
  }

  Future<bool> applyMatchingPreset(VideoOrAudioItem media) async {
    if (!Platform.isLinux) return false;
    final candidates = presets
        .where((preset) => preset.autoRule?.hasConditions ?? false)
        .toList();
    if (candidates.isEmpty) return false;

    final needsMetadata =
        candidates.any((preset) => preset.autoRule!.requiresVideoMetadata);
    final needsPowerSource =
        candidates.any((preset) => preset.autoRule!.requiresPowerSource);
    var metadata = MediaPresetMetadata(fileName: media.name);
    final canProbeLocalMedia = media.sourceDevice == null &&
        media.audioCaptureDevice == null &&
        !media.isDvbTimeshift &&
        !media.isV4l2Timeshift;
    if (needsMetadata && canProbeLocalMedia) {
      try {
        metadata = await _metadataLoader.load(media);
      } on ProcessException catch (error) {
        _logMetadataFailure(media, error);
      } on TimeoutException catch (error) {
        _logMetadataFailure(media, error);
      } on FormatException catch (error) {
        _logMetadataFailure(media, error);
      }
    }
    final onAcPower =
        needsPowerSource ? await _powerSourceReader.readOnAcPower() : null;
    metadata = MediaPresetMetadata(
      fileName: metadata.fileName,
      albumName: metadata.albumName,
      videoFourCc: metadata.videoFourCc,
      durationSeconds: metadata.durationSeconds,
      width: metadata.width,
      height: metadata.height,
      framesPerSecond: metadata.framesPerSecond,
      onAcPower: onAcPower,
    );

    for (final preset in candidates) {
      if (preset.autoRule!.matches(metadata)) {
        await activatePreset(preset.id, automatic: true);
        return true;
      }
    }
    return false;
  }

  Future<void> resetCorruptedStore() async {
    await _storage.saveData(
      RpKeysConstants.miscPresetsKey,
      _encodePresets(const []),
    );
    presets.clear();
    activePresetId.value = '';
    loadError.value = '';
    update();
  }

  MiscPreset _findPreset(String id) {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    throw StateError('The selected preset no longer exists.');
  }

  String _newPresetId() {
    String id;
    do {
      id =
          '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';
    } while (presets.any((preset) => preset.id == id));
    return id;
  }

  void _restore(Object stored) {
    if (stored is! Map || stored['schemaVersion'] != schemaVersion) {
      throw const FormatException('Preset storage has an unsupported format.');
    }
    final rawPresets = stored['presets'];
    if (rawPresets is! List || rawPresets.length > maxPresets) {
      throw const FormatException('Preset storage contains an invalid list.');
    }
    final currentSettings = SettingsController.to.settings;
    final restored = rawPresets
        .map(
          (entry) => MiscPreset.fromJson(
            entry,
            currentSettings: currentSettings,
          ),
        )
        .toList();
    final ids = restored.map((preset) => preset.id).toSet();
    final names = restored.map((preset) => preset.name.toLowerCase()).toSet();
    if (ids.length != restored.length || names.length != restored.length) {
      throw const FormatException(
        'Preset storage contains duplicate IDs or names.',
      );
    }
    presets.assignAll(restored);
  }

  Future<void> _savePresets(List<MiscPreset> updated) async {
    await _storage.saveData(
      RpKeysConstants.miscPresetsKey,
      _encodePresets(updated),
    );
    presets.assignAll(updated);
    update();
  }

  Map<String, dynamic> _encodePresets(List<MiscPreset> entries) => {
        'schemaVersion': schemaVersion,
        'presets': entries.map((preset) => preset.toJson()).toList(),
      };

  String _validatedName(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty ||
        normalized.length > MiscPreset.maxNameLength ||
        normalized.contains(RegExp(r'[\r\n]'))) {
      throw const FormatException('Preset name is invalid.');
    }
    return normalized;
  }

  void _ensureUniqueName(String name, {String? exceptId}) {
    if (presets.any(
      (preset) =>
          preset.id != exceptId &&
          preset.name.toLowerCase() == name.toLowerCase(),
    )) {
      throw const FormatException('A preset with that name already exists.');
    }
  }

  String _uniqueCopyName(String sourceName) {
    var suffix = 2;
    var candidate = '$sourceName (copy)';
    while (presets.any(
      (preset) => preset.name.toLowerCase() == candidate.toLowerCase(),
    )) {
      suffix++;
      candidate = '$sourceName (copy $suffix)';
    }
    if (candidate.length > MiscPreset.maxNameLength) {
      candidate = '${sourceName.substring(0, 42)} (copy $suffix)';
    }
    return candidate;
  }

  void _ensureStorageAvailable() {
    if (loadError.isNotEmpty) {
      throw StateError('Preset storage must be reset before it can be edited.');
    }
  }

  void _logMetadataFailure(VideoOrAudioItem media, Object error) {
    if (Get.isRegistered<DeveloperLogController>()) {
      DeveloperLogController.to.log(
        'Could not read media metadata for automatic presets '
        '(${media.name}): $error',
      );
    }
    RpSnackbar.warning(
      message: LocaleKeys.miscPresetMetadataUnavailable.trParams({
        'error': error.toString(),
      }),
      duration: const Duration(seconds: 6),
    );
  }
}
