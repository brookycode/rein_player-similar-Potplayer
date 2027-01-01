import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/app_info.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:url_launcher/url_launcher.dart';

enum LinuxUpdateCheckStatus { updateAvailable, upToDate, skippedRecently }

class LinuxUpdateCheckResult {
  const LinuxUpdateCheckResult(this.status, {this.version, this.releaseUrl});

  final LinuxUpdateCheckStatus status;
  final String? version;
  final Uri? releaseUrl;
}

class LinuxUpdateCheckService {
  static final instance = LinuxUpdateCheckService();

  LinuxUpdateCheckService({
    http.Client? client,
    RpLocalStorage? storage,
  })  : _client = client ?? http.Client(),
        _storage = storage ?? RpLocalStorage();

  final http.Client _client;
  final RpLocalStorage _storage;

  Future<LinuxUpdateCheckResult> check({bool force = false}) async {
    if (!force && !SettingsController.to.settings.checkUpdatesAtStartup) {
      return const LinuxUpdateCheckResult(
        LinuxUpdateCheckStatus.skippedRecently,
      );
    }

    final lastCheck = DateTime.tryParse(
      _storage.readData<String>(RpKeysConstants.lastLinuxUpdateCheckAtKey) ??
          '',
    );
    if (!force &&
        lastCheck != null &&
        DateTime.now().difference(lastCheck) < const Duration(days: 1)) {
      return const LinuxUpdateCheckResult(
        LinuxUpdateCheckStatus.skippedRecently,
      );
    }

    final repository = Uri.parse(AppInfo.repository);
    if (repository.pathSegments.length < 2) {
      throw const FormatException('Invalid GitHub repository URL.');
    }
    final owner = repository.pathSegments[0];
    final name = repository.pathSegments[1].replaceFirst(RegExp(r'\.git$'), '');
    final response = await _client.get(
      Uri.https(
        'api.github.com',
        '/repos/$owner/$name/releases/latest',
      ),
      headers: const {
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'ReinPlayer-Linux',
      },
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw http.ClientException(
        'GitHub release lookup returned HTTP ${response.statusCode}.',
      );
    }

    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('GitHub returned an invalid release.');
    }
    final tag = body['tag_name'];
    final releaseUrl = body['html_url'];
    if (tag is! String || releaseUrl is! String) {
      throw const FormatException(
        'GitHub release is missing its version or web URL.',
      );
    }
    final parsedReleaseUrl = Uri.tryParse(releaseUrl);
    if (parsedReleaseUrl == null ||
        parsedReleaseUrl.scheme != 'https' ||
        parsedReleaseUrl.host != 'github.com') {
      throw const FormatException('GitHub returned an invalid release URL.');
    }

    final installedVersion = await PackageInfo.fromPlatform();
    final isNewer = isVersionNewer(tag, installedVersion.version);
    await _storage.saveData(
      RpKeysConstants.lastLinuxUpdateCheckAtKey,
      DateTime.now().toIso8601String(),
    );
    return LinuxUpdateCheckResult(
      isNewer
          ? LinuxUpdateCheckStatus.updateAvailable
          : LinuxUpdateCheckStatus.upToDate,
      version: tag,
      releaseUrl: parsedReleaseUrl,
    );
  }

  Future<void> checkAtStartup() async {
    try {
      final result = await check();
      if (result.status == LinuxUpdateCheckStatus.updateAvailable) {
        await _showRelease(result);
      }
    } on Exception catch (error) {
      if (Get.isRegistered<DeveloperLogController>()) {
        DeveloperLogController.to.log(
          'Automatic update check failed: $error',
        );
      } else {
        debugPrint('Automatic update check failed: $error');
      }
    }
  }

  Future<void> showResult(LinuxUpdateCheckResult result) async {
    if (result.status == LinuxUpdateCheckStatus.updateAvailable) {
      await _showRelease(result);
    } else if (result.status == LinuxUpdateCheckStatus.upToDate) {
      RpSnackbar.info(message: LocaleKeys.preferencesUpdateCurrent.tr);
    }
  }

  Future<void> _showRelease(LinuxUpdateCheckResult result) async {
    final version = result.version;
    final releaseUrl = result.releaseUrl;
    if (version == null || releaseUrl == null) {
      throw StateError('An update result must include a version and URL.');
    }

    await Get.dialog<void>(
      AlertDialog(
        title: Text(LocaleKeys.preferencesUpdateAvailable.tr),
        content: Text(
          LocaleKeys.preferencesUpdateAvailableHelp.trParams({
            'version': version,
          }),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: () async {
              final opened = await launchUrl(
                releaseUrl,
                mode: LaunchMode.externalApplication,
              );
              if (!opened) {
                RpSnackbar.error(
                  message: LocaleKeys.preferencesUpdateOpenFailed.tr,
                );
              }
              Get.back();
            },
            child: Text(LocaleKeys.preferencesOpenRelease.tr),
          ),
        ],
      ),
    );
  }

  static bool isVersionNewer(String latest, String installed) {
    return _compareVersions(latest, installed) > 0;
  }

  static int _compareVersions(String first, String second) {
    final firstVersion = _parseVersion(first);
    final secondVersion = _parseVersion(second);
    for (var index = 0; index < 3; index++) {
      final comparison = firstVersion.parts[index].compareTo(
        secondVersion.parts[index],
      );
      if (comparison != 0) return comparison;
    }

    final firstPrerelease = firstVersion.prerelease;
    final secondPrerelease = secondVersion.prerelease;
    if (firstPrerelease == null && secondPrerelease == null) return 0;
    if (firstPrerelease == null) return 1;
    if (secondPrerelease == null) return -1;
    for (var index = 0;
        index < firstPrerelease.length && index < secondPrerelease.length;
        index++) {
      final firstPart = firstPrerelease[index];
      final secondPart = secondPrerelease[index];
      final firstIsNumeric = int.tryParse(firstPart);
      final secondIsNumeric = int.tryParse(secondPart);
      if (firstIsNumeric != null && secondIsNumeric != null) {
        final comparison = firstIsNumeric.compareTo(secondIsNumeric);
        if (comparison != 0) return comparison;
      } else if (firstIsNumeric != null) {
        return -1;
      } else if (secondIsNumeric != null) {
        return 1;
      } else {
        final comparison = firstPart.compareTo(secondPart);
        if (comparison != 0) return comparison;
      }
    }
    return firstPrerelease.length.compareTo(secondPrerelease.length);
  }

  static _ParsedVersion _parseVersion(String value) {
    final match = RegExp(
      r'^[vV]?(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?(?:\+[0-9A-Za-z.-]+)?$',
    ).firstMatch(value.trim());
    if (match == null) {
      throw FormatException('Invalid semantic version: $value');
    }
    return _ParsedVersion(
      [
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      ],
      match.group(4)?.split('.'),
    );
  }
}

class _ParsedVersion {
  const _ParsedVersion(this.parts, this.prerelease);

  final List<int> parts;
  final List<String>? prerelease;
}
