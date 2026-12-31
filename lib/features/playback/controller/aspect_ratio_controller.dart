import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/aspect_ratio_configuration.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class AspectRatioController extends GetxController {
  static AspectRatioController get to => Get.find();

  final configuration = AspectRatioConfiguration.defaultValue.obs;

  @override
  void onInit() {
    super.onInit();
    configuration.value =
        SettingsController.to.settings.aspectRatioConfiguration;
  }

  bool get isSupported =>
      SettingsController.to.settings.playbackBackend == PlaybackBackendKind.mpv;

  Future<void> cycleMode() async {
    const modes = AspectRatioMode.values;
    final nextIndex =
        (modes.indexOf(configuration.value.mode) + 1) % modes.length;
    await updateConfiguration(
      configuration.value.copyWith(mode: modes[nextIndex]),
    );
  }

  Future<void> cycleOverride() async {
    const overrides = AspectRatioOverride.values;
    final nextIndex =
        (overrides.indexOf(configuration.value.aspectRatioOverride) + 1) %
            overrides.length;
    await updateConfiguration(
      configuration.value.copyWith(aspectRatioOverride: overrides[nextIndex]),
    );
  }

  Future<bool> updateConfiguration(
    AspectRatioConfiguration nextConfiguration,
  ) async {
    if (!isSupported) {
      RpSnackbar.warning(message: LocaleKeys.aspectRatioMpvOnly.tr);
      return false;
    }
    final validated =
        AspectRatioConfiguration.fromJson(nextConfiguration.toJson());
    try {
      await SettingsController.to.updateAspectRatioConfiguration(validated);
      configuration.value = validated;
      return true;
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.aspectRatioSaveFailed.trParams({
          'error': error.toString(),
        }),
      );
      return false;
    }
  }

  void showUnsupportedNotice() {
    RpSnackbar.warning(message: LocaleKeys.aspectRatioMpvOnly.tr);
  }
}
