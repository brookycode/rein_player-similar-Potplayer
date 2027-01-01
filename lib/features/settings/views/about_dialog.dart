import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/app_info.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';
import 'package:url_launcher/url_launcher.dart';

class RpAboutDialog extends StatefulWidget {
  const RpAboutDialog({super.key});

  @override
  State<RpAboutDialog> createState() => _RpAboutDialogState();
}

class _RpAboutDialogState extends State<RpAboutDialog> {
  String _version = AppInfo.version;
  String _buildNumber = AppInfo.buildNumber;
  String _packageAppName = AppInfo.appName;
  final String _description = AppInfo.description;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _version = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
        _packageAppName = packageInfo.appName;
      });
    } catch (e) {
      // do nothing
    }
  }

  Future<void> _openGitHub() async {
    try {
      await launchUrl(Uri.parse(AppInfo.repository));
    } catch (e) {
      RpSnackbar.error(
          message: LocaleKeys.snackErrorLaunchingUrl.trArgsFmt([e]));
    }
  }

  Future<void> _openLicense() async {
    final licenseUri =
        Uri.parse('${AppInfo.repository.replaceFirst(RegExp(r'/$'), '')}'
            '/blob/main/LICENSE');
    try {
      final opened = await launchUrl(
        licenseUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        RpSnackbar.error(
            message: LocaleKeys.snackErrorLaunchingUrl.trArgsFmt([
          licenseUri.toString(),
        ]));
      }
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.snackErrorLaunchingUrl.trArgsFmt([error]),
      );
    }
  }

  Future<void> _copyAppInfo() async {
    final fullVersion =
        '$_version${_buildNumber.isNotEmpty ? '+$_buildNumber' : ''}';
    final summary = <String>[
      '$_packageAppName $fullVersion',
      'Platform: ${Platform.operatingSystem} '
          '${Platform.operatingSystemVersion}',
      'Dart: ${Platform.version.split(' ').first}',
      'Repository: ${AppInfo.repository}',
      'License: GPL-3.0',
    ];
    await Clipboard.setData(ClipboardData(text: summary.join('\n')));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: RpColors.gray_900,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App Logo
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/reinplayer.png',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback to icon if image fails to load
                    return Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: RpColors.gray_800,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.play_circle_outline,
                        size: 48,
                        color: RpColors.white,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // App Name
              Text(
                AppInfo.appName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: RpColors.white,
                    ),
              ),
              const SizedBox(height: 8),

              // Version
              Text(
                LocaleKeys.aboutVersion.trArgsFmt([
                  '$_version${_buildNumber.isNotEmpty ? '+$_buildNumber' : ''}'
                ]),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: RpColors.white_300,
                    ),
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                _description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: RpColors.white_50,
                    ),
              ),
              const SizedBox(height: 16),

              Text(
                '${LocaleKeys.aboutPlatform.tr}: '
                '${Platform.operatingSystem} '
                '${Platform.operatingSystemVersion}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: RpColors.white_300,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${LocaleKeys.aboutDartRuntime.tr}: '
                '${Platform.version.split(' ').first}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: RpColors.white_300,
                    ),
              ),
              const SizedBox(height: 16),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: _openGitHub,
                    icon: const Icon(Icons.code, size: 16),
                    label: Text(LocaleKeys.aboutViewOnGitHub.tr),
                  ),
                  TextButton.icon(
                    onPressed: _openLicense,
                    icon: const Icon(Icons.gavel, size: 16),
                    label: Text(LocaleKeys.aboutViewLicense.tr),
                  ),
                  TextButton.icon(
                    onPressed: _copyAppInfo,
                    icon: const Icon(Icons.copy, size: 16),
                    label: Text(LocaleKeys.aboutCopyInfo.tr),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RpColors.accent,
                    foregroundColor: RpColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(LocaleKeys.close.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
