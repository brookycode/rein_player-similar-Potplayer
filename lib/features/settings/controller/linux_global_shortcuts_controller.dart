import 'dart:async';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LinuxGlobalShortcutsController extends GetxController {
  static LinuxGlobalShortcutsController get to => Get.find();

  static const _portalService = 'org.freedesktop.portal.Desktop';
  static const _portalPath = '/org/freedesktop/portal/desktop';
  static const _portalInterface = 'org.freedesktop.portal.GlobalShortcuts';
  static const _sessionInterface = 'org.freedesktop.portal.Session';

  DBusClient? _client;
  DBusObjectPath? _sessionPath;
  StreamSubscription<DBusSignal>? _activationSubscription;

  @override
  void onReady() {
    super.onReady();
    if (Platform.isLinux &&
        SettingsController.to.settings.globalMediaShortcutsEnabled) {
      unawaited(_enableWithLog());
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('Global shortcuts are available on Linux only.');
    }
    if (!enabled) {
      await _closeSession();
      return;
    }
    if (_client != null) return;

    final client = DBusClient.session();
    _client = client;
    try {
      final token =
          'reinplayer_${pid}_${DateTime.now().microsecondsSinceEpoch}';
      final createResult = await _callPortalRequest(
        client,
        method: 'CreateSession',
        values: [
          DBusDict.stringVariant({
            'handle_token': DBusString(token),
            'session_handle_token': DBusString(token),
          }),
        ],
      );
      final sessionHandle = createResult['session_handle'];
      if (sessionHandle is! DBusString) {
        throw const FormatException(
          'The desktop portal did not return a global shortcuts session.',
        );
      }
      final sessionPath = DBusObjectPath(sessionHandle.value);
      _sessionPath = sessionPath;
      _activationSubscription = DBusSignalStream(
        client,
        sender: _portalService,
        path: DBusObjectPath(_portalPath),
        interface: _portalInterface,
        name: 'Activated',
        signature: DBusSignature('osta{sv}'),
      ).listen(
        _onActivated,
        onError: (Object error) => _reportFailure(error),
      );

      final shortcuts = DBusArray(
        DBusSignature('(sa{sv})'),
        [
          _shortcut('play_pause', LocaleKeys.kbdPlayPause.tr),
          _shortcut('next_track', LocaleKeys.kbdNextTrack.tr),
          _shortcut('previous_track', LocaleKeys.kbdPreviousTrack.tr),
          _shortcut('volume_up', LocaleKeys.kbdVolumeUp.tr),
          _shortcut('volume_down', LocaleKeys.kbdVolumeDown.tr),
        ],
      );
      final bound = await _callPortalRequest(
        client,
        method: 'BindShortcuts',
        values: [
          sessionPath,
          shortcuts,
          const DBusString(''),
          DBusDict.stringVariant(const {}),
        ],
      );
      final registered = bound['shortcuts'];
      if (registered is! DBusArray || registered.children.isEmpty) {
        throw StateError('No global shortcuts were accepted by the portal.');
      }
    } on Object {
      await _closeSessionSafely();
      rethrow;
    }
  }

  DBusStruct _shortcut(String id, String description) => DBusStruct([
        DBusString(id),
        DBusDict.stringVariant({
          'description': DBusString(description),
        }),
      ]);

  Future<Map<String, DBusValue>> _callPortalRequest(
    DBusClient client, {
    required String method,
    required Iterable<DBusValue> values,
  }) async {
    final response = Completer<DBusSignal>();
    DBusObjectPath? requestPath;
    final earlyResponses = <DBusSignal>[];
    final subscription = DBusSignalStream(
      client,
      sender: _portalService,
      interface: 'org.freedesktop.portal.Request',
      name: 'Response',
      signature: DBusSignature('ua{sv}'),
    ).listen(
      (signal) {
        final expectedPath = requestPath;
        if (expectedPath == null) {
          earlyResponses.add(signal);
        } else if (signal.path == expectedPath && !response.isCompleted) {
          response.complete(signal);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!response.isCompleted) response.completeError(error, stackTrace);
      },
    );
    try {
      final methodResult = await client.callMethod(
        destination: _portalService,
        path: DBusObjectPath(_portalPath),
        interface: _portalInterface,
        name: method,
        values: values,
      );
      requestPath = methodResult.returnValues.single.asObjectPath();
      for (final signal in earlyResponses) {
        if (signal.path == requestPath && !response.isCompleted) {
          response.complete(signal);
          break;
        }
      }
      final signal = await response.future.timeout(
        const Duration(minutes: 2),
      );
      final responseCode = signal.values[0].asUint32();
      if (responseCode != 0) {
        throw StateError(
          responseCode == 1
              ? 'The global shortcut request was cancelled.'
              : 'The desktop portal rejected the global shortcut request.',
        );
      }
      return signal.values[1].asStringVariantDict();
    } finally {
      await subscription.cancel();
    }
  }

  void _onActivated(DBusSignal signal) {
    if (_sessionPath == null ||
        signal.values.length < 2 ||
        signal.values[0].asObjectPath() != _sessionPath) {
      return;
    }
    unawaited(_activateAction(signal.values[1].asString()));
  }

  Future<void> _activateAction(String action) async {
    try {
      switch (action) {
        case 'play_pause':
          final video = VideoAndControlController.to;
          if (video.currentVideo.value == null) return;
          if (SettingsController.to.settings.playbackBackend ==
              PlaybackBackendKind.mpv) {
            if (video.isVideoPlaying.value) {
              await video.videoPlayerController.player.pause();
            } else {
              await video.videoPlayerController.player.play();
            }
          } else if (video.isVideoPlaying.value) {
            await NativePlaybackBackendController.to.pause();
          } else {
            await NativePlaybackBackendController.to.play();
          }
        case 'next_track':
          ControlsController.to.goNextItemInPlaylist();
        case 'previous_track':
          ControlsController.to.goPreviousItemInPlaylist();
        case 'volume_up':
          await VolumeController.to.updateVolume(
            (VolumeController.to.currentVolume.value + 0.05).clamp(0.0, 1.0),
          );
        case 'volume_down':
          await VolumeController.to.updateVolume(
            (VolumeController.to.currentVolume.value - 0.05).clamp(0.0, 1.0),
          );
      }
    } on Exception catch (error) {
      _reportFailure(error);
    }
  }

  Future<void> _closeSession() async {
    final client = _client;
    final sessionPath = _sessionPath;
    _client = null;
    _sessionPath = null;
    await _activationSubscription?.cancel();
    _activationSubscription = null;
    if (client == null) return;

    try {
      if (sessionPath != null) {
        await client.callMethod(
          destination: _portalService,
          path: sessionPath,
          interface: _sessionInterface,
          name: 'Close',
        );
      }
    } finally {
      await client.close();
    }
  }

  Future<void> _closeSessionSafely() async {
    try {
      await _closeSession();
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not close the portal global shortcuts session: $error',
      );
    }
  }

  Future<void> _enableWithLog() async {
    try {
      await setEnabled(true);
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not enable portal global shortcuts: $error',
      );
      await SettingsController.to.updateWindowPlaybackPreferences(
        globalMediaShortcutsEnabled: false,
      );
      RpSnackbar.error(
        message: LocaleKeys.preferencesGlobalShortcutsFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  void _reportFailure(Object error) {
    DeveloperLogController.to.log('Global shortcut action failed: $error');
    RpSnackbar.error(
      message: LocaleKeys.preferencesGlobalShortcutsFailed.trParams({
        'error': error.toString(),
      }),
    );
  }

  @override
  void onClose() {
    unawaited(_closeSessionSafely());
    super.onClose();
  }
}
