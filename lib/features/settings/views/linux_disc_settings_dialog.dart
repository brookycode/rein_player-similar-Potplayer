import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LinuxDiscSettingsDialog {
  LinuxDiscSettingsDialog._();

  static Future<void> show(BuildContext context) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    final languagesController = TextEditingController(
      text: SettingsController.to.settings.discPreferredAudioLanguages,
    );
    final minimumTitleLengthController = TextEditingController(
      text: SettingsController.to.settings.discBluRayMinimumTitleLengthSeconds
          .toString(),
    );
    var resumeBehavior = SettingsController.to.settings.discResumeBehavior;
    var subtitlesEnabled = SettingsController.to.settings.discSubtitlesEnabled;
    var selectMainBluRayPlaylist =
        SettingsController.to.settings.discSelectMainBluRayPlaylist;
    var promptForBluRayPlaylist =
        SettingsController.to.settings.discPromptForBluRayPlaylist;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            backgroundColor: RpColors.gray_900,
            scrollable: true,
            title: Text(
              LocaleKeys.linuxDiscSettings.tr,
              style: const TextStyle(color: RpColors.white),
            ),
            content: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: languagesController,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.linuxDiscAudioLanguages.tr,
                      hintText: 'eng,ind',
                    ),
                    style: const TextStyle(color: RpColors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    LocaleKeys.linuxDiscAudioLanguagesHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: minimumTitleLengthController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText:
                          LocaleKeys.linuxDiscBluRayMinimumTitleLength.tr,
                    ),
                    style: const TextStyle(color: RpColors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    LocaleKeys.linuxDiscBluRayMinimumTitleLengthHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.linuxDiscSelectMainBluRayPlaylist.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: selectMainBluRayPlaylist,
                    onChanged: (enabled) =>
                        setState(() => selectMainBluRayPlaylist = enabled),
                  ),
                  Text(
                    LocaleKeys.linuxDiscSelectMainBluRayPlaylistHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.linuxDiscPromptForBluRayPlaylist.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: promptForBluRayPlaylist,
                    onChanged: (enabled) =>
                        setState(() => promptForBluRayPlaylist = enabled),
                  ),
                  Text(
                    LocaleKeys.linuxDiscPromptForBluRayPlaylistHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.linuxDiscSubtitlesEnabled.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: subtitlesEnabled,
                    onChanged: (enabled) =>
                        setState(() => subtitlesEnabled = enabled),
                  ),
                  Text(
                    LocaleKeys.linuxDiscSubtitlesHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: LocaleKeys.linuxDiscResumeBehavior.tr,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<DiscResumeBehavior>(
                        isExpanded: true,
                        value: resumeBehavior,
                        items: DiscResumeBehavior.values
                            .map(
                              (behavior) => DropdownMenuItem(
                                value: behavior,
                                child: Text(_resumeBehaviorLabel(behavior)),
                              ),
                            )
                            .toList(),
                        onChanged: (behavior) {
                          if (behavior != null) {
                            setState(() => resumeBehavior = behavior);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(LocaleKeys.cancel.tr),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await SettingsController.to.updateDiscPreferences(
                      preferredAudioLanguages: languagesController.text,
                      subtitlesEnabled: subtitlesEnabled,
                      resumeBehavior: resumeBehavior,
                      bluRayMinimumTitleLengthSeconds: _parseMinimumTitleLength(
                        minimumTitleLengthController.text,
                      ),
                      selectMainBluRayPlaylist: selectMainBluRayPlaylist,
                      promptForBluRayPlaylist: promptForBluRayPlaylist,
                    );
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);
                    RpSnackbar.success(
                      message: LocaleKeys.linuxDiscSettingsSaved.tr,
                    );
                  } catch (error) {
                    RpSnackbar.error(message: error.toString());
                  }
                },
                child: Text(LocaleKeys.save.tr),
              ),
            ],
          ),
        ),
      );
    } finally {
      languagesController.dispose();
      minimumTitleLengthController.dispose();
    }
  }

  static int _parseMinimumTitleLength(String value) {
    final seconds = int.tryParse(value);
    if (seconds == null ||
        seconds < Settings.minDiscBluRayMinimumTitleLengthSeconds ||
        seconds > Settings.maxDiscBluRayMinimumTitleLengthSeconds) {
      throw FormatException(
        LocaleKeys.linuxDiscBluRayMinimumTitleLengthInvalid.tr,
      );
    }
    return seconds;
  }

  static String _resumeBehaviorLabel(DiscResumeBehavior behavior) =>
      switch (behavior) {
        DiscResumeBehavior.resumeAutomatically =>
          LocaleKeys.linuxDiscResumeAutomatic.tr,
        DiscResumeBehavior.prompt => LocaleKeys.linuxDiscResumePrompt.tr,
        DiscResumeBehavior.startFromBeginning =>
          LocaleKeys.linuxDiscStartFromBeginning.tr,
      };
}
