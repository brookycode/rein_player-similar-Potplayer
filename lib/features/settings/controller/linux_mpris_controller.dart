import 'dart:async';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:window_manager/window_manager.dart';

class LinuxMprisController extends GetxController {
  static LinuxMprisController get to => Get.find();

  final _playerObject = _MprisPlayerObject();
  DBusClient? _client;
  String? _busName;
  Worker? _mediaWorker;
  Worker? _playingWorker;
  Worker? _durationWorker;
  Worker? _volumeWorker;
  Worker? _speedWorker;

  @override
  void onReady() {
    super.onReady();
    if (!Platform.isLinux) return;
    _mediaWorker = ever(
      VideoAndControlController.to.currentVideo,
      (_) => unawaited(_playerObject.emitPlaybackProperties()),
    );
    _playingWorker = ever(
      VideoAndControlController.to.isVideoPlaying,
      (_) => unawaited(_playerObject.emitPlaybackProperties()),
    );
    _durationWorker = ever(
      ControlsController.to.videoDuration,
      (_) => unawaited(_playerObject.emitPlaybackProperties()),
    );
    _volumeWorker = ever(
      VolumeController.to.currentVolume,
      (_) => unawaited(_playerObject.emitPlayerProperties()),
    );
    _speedWorker = ever(
      PlaybackSpeedController.to.currentSpeed,
      (_) => unawaited(_playerObject.emitPlayerProperties()),
    );
    if (SettingsController.to.settings.systemMediaControlsEnabled) {
      unawaited(_enableWithLog());
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('MPRIS media controls are available on Linux.');
    }
    if (enabled) {
      if (_client != null) return;
      final client = DBusClient.session();
      final busName = 'org.mpris.MediaPlayer2.reinplayer.pid${pid.toString()}';
      try {
        final nameReply = await client.requestName(
          busName,
          flags: {DBusRequestNameFlag.doNotQueue},
        );
        if (nameReply != DBusRequestNameReply.primaryOwner &&
            nameReply != DBusRequestNameReply.alreadyOwner) {
          throw StateError('The MPRIS service name is already in use.');
        }
        await client.registerObject(_playerObject);
        _client = client;
        _busName = busName;
        await _playerObject.emitPlaybackProperties();
      } on Object {
        await client.close();
        rethrow;
      }
    } else {
      final client = _client;
      if (client == null) return;
      await client.unregisterObject(_playerObject);
      final busName = _busName;
      if (busName != null) await client.releaseName(busName);
      _client = null;
      _busName = null;
      await client.close();
    }
  }

  Future<void> _enableWithLog() async {
    try {
      await setEnabled(true);
    } on Exception catch (error) {
      DeveloperLogController.to
          .log('Could not start MPRIS integration: $error');
      await SettingsController.to.updateWindowPlaybackPreferences(
        systemMediaControlsEnabled: false,
      );
    }
  }

  Future<void> _disableWithLog() async {
    try {
      await setEnabled(false);
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not stop MPRIS integration cleanly: $error',
      );
    }
  }

  @override
  void onClose() {
    _mediaWorker?.dispose();
    _playingWorker?.dispose();
    _durationWorker?.dispose();
    _volumeWorker?.dispose();
    _speedWorker?.dispose();
    unawaited(_disableWithLog());
    super.onClose();
  }
}

class _MprisPlayerObject extends DBusObject {
  static const rootInterface = 'org.mpris.MediaPlayer2';
  static const playerInterface = 'org.mpris.MediaPlayer2.Player';
  static const objectPath = '/org/mpris/MediaPlayer2';

  _MprisPlayerObject() : super(DBusObjectPath(objectPath));

  VideoAndControlController get _video => VideoAndControlController.to;
  ControlsController get _controls => ControlsController.to;

  DBusValue _metadata() {
    final media = _video.currentVideo.value;
    if (media == null) return DBusDict.stringVariant(const {});

    final locationUri = Uri.tryParse(media.location);
    final uri = locationUri != null && locationUri.hasScheme
        ? media.location
        : Uri.file(media.location).toString();
    final trackId = media.location.hashCode.abs();
    final values = <String, DBusValue>{
      'mpris:trackid': DBusObjectPath('$objectPath/track/$trackId'),
      'xesam:title': DBusString(media.name),
      'xesam:url': DBusString(uri),
    };
    final duration = _controls.videoDuration.value;
    if (duration != null) {
      values['mpris:length'] = DBusInt64(duration.inMicroseconds);
    }
    return DBusDict.stringVariant(values);
  }

  Map<String, DBusValue> _rootProperties() => {
        'CanQuit': const DBusBoolean(false),
        'CanRaise': const DBusBoolean(true),
        'HasTrackList': const DBusBoolean(false),
        'Identity': const DBusString('Rein Player'),
        'DesktopEntry': const DBusString('reinplayer'),
        'SupportedUriSchemes': DBusArray.string(['file', 'http', 'https']),
        'SupportedMimeTypes': DBusArray.string(const []),
      };

  Map<String, DBusValue> _playerProperties() {
    final hasMedia = _video.currentVideo.value != null;
    return {
      'PlaybackStatus': DBusString(
        !hasMedia
            ? 'Stopped'
            : _video.isVideoCompleted.value
                ? 'Stopped'
                : _video.isVideoPlaying.value
                    ? 'Playing'
                    : 'Paused',
      ),
      'LoopStatus': DBusString(
        SettingsController.to.settings.playbackRepeatMode.name == 'off'
            ? 'None'
            : SettingsController.to.settings.playbackRepeatMode.name ==
                    'currentItem'
                ? 'Track'
                : 'Playlist',
      ),
      'Rate': DBusDouble(
        Get.isRegistered<PlaybackSpeedController>()
            ? PlaybackSpeedController.to.currentSpeed.value
            : 1,
      ),
      'Shuffle': DBusBoolean(SettingsController.to.settings.shufflePlayback),
      'Metadata': _metadata(),
      'Volume': DBusDouble(
        Get.isRegistered<VolumeController>()
            ? VolumeController.to.currentVolume.value
            : 1,
      ),
      'Position': DBusInt64(
        _controls.videoPosition.value?.inMicroseconds ?? 0,
      ),
      'MinimumRate': const DBusDouble(0.25),
      'MaximumRate': const DBusDouble(2),
      'CanGoNext': DBusBoolean(hasMedia),
      'CanGoPrevious': DBusBoolean(hasMedia),
      'CanPlay': DBusBoolean(hasMedia),
      'CanPause': DBusBoolean(hasMedia),
      'CanSeek': DBusBoolean(hasMedia),
      'CanControl': const DBusBoolean(true),
    };
  }

  @override
  List<DBusIntrospectInterface> introspect() => [
        DBusIntrospectInterface(
          rootInterface,
          methods: [
            DBusIntrospectMethod('Raise'),
            DBusIntrospectMethod('Quit'),
          ],
          properties: [
            for (final entry in _rootProperties().entries)
              DBusIntrospectProperty(
                entry.key,
                entry.value.signature,
                access: const {
                  'LoopStatus',
                  'Rate',
                  'Shuffle',
                  'Volume',
                }.contains(entry.key)
                    ? DBusPropertyAccess.readwrite
                    : DBusPropertyAccess.read,
              ),
          ],
        ),
        DBusIntrospectInterface(
          playerInterface,
          methods: [
            DBusIntrospectMethod('Next'),
            DBusIntrospectMethod('Previous'),
            DBusIntrospectMethod('Pause'),
            DBusIntrospectMethod('PlayPause'),
            DBusIntrospectMethod('Stop'),
            DBusIntrospectMethod('Play'),
            DBusIntrospectMethod(
              'Seek',
              args: [
                DBusIntrospectArgument(
                  DBusSignature('x'),
                  DBusArgumentDirection.in_,
                  name: 'Offset',
                ),
              ],
            ),
            DBusIntrospectMethod(
              'SetPosition',
              args: [
                DBusIntrospectArgument(
                  DBusSignature('o'),
                  DBusArgumentDirection.in_,
                  name: 'TrackId',
                ),
                DBusIntrospectArgument(
                  DBusSignature('x'),
                  DBusArgumentDirection.in_,
                  name: 'Position',
                ),
              ],
            ),
            DBusIntrospectMethod(
              'OpenUri',
              args: [
                DBusIntrospectArgument(
                  DBusSignature('s'),
                  DBusArgumentDirection.in_,
                  name: 'Uri',
                ),
              ],
            ),
          ],
          signals: [
            DBusIntrospectSignal(
              'Seeked',
              args: [
                DBusIntrospectArgument(
                  DBusSignature('x'),
                  DBusArgumentDirection.out,
                  name: 'Position',
                ),
              ],
            ),
          ],
          properties: [
            for (final entry in _playerProperties().entries)
              DBusIntrospectProperty(
                entry.key,
                entry.value.signature,
                access: const {
                  'LoopStatus',
                  'Rate',
                  'Shuffle',
                  'Volume',
                }.contains(entry.key)
                    ? DBusPropertyAccess.readwrite
                    : DBusPropertyAccess.read,
              ),
          ],
        ),
      ];

  @override
  Future<DBusMethodResponse> handleMethodCall(
    DBusMethodCall methodCall,
  ) async {
    try {
      if (methodCall.interface == rootInterface) {
        if (methodCall.name == 'Raise') {
          await windowManager.show();
          await windowManager.focus();
          return DBusMethodSuccessResponse();
        }
        if (methodCall.name == 'Quit') {
          return DBusMethodErrorResponse.failed(
            'Quitting from system media controls is disabled.',
          );
        }
        return DBusMethodErrorResponse.unknownMethod();
      }
      if (methodCall.interface != playerInterface) {
        return DBusMethodErrorResponse.unknownInterface();
      }

      switch (methodCall.name) {
        case 'Next':
          _controls.goNextItemInPlaylist();
        case 'Previous':
          _controls.goPreviousItemInPlaylist();
        case 'Pause':
          await _setPlaying(false);
        case 'PlayPause':
          await _setPlaying(!_video.isVideoPlaying.value);
        case 'Play':
          await _setPlaying(true);
        case 'Stop':
          await _controls.stop();
        case 'Seek':
          if (methodCall.signature != DBusSignature('x')) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          await _controls.jumpBy(
            Duration(microseconds: methodCall.values.single.asInt64()),
          );
          await _emitSeeked();
        case 'SetPosition':
          if (methodCall.signature != DBusSignature('ox')) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          final trackId = methodCall.values[0].asObjectPath().value;
          final activeTrackId = (_metadata() as DBusDict)
              .children[const DBusString('mpris:trackid')]
              ?.asVariant()
              .asObjectPath()
              .value;
          if (trackId == activeTrackId) {
            await _controls.seekTo(
              Duration(microseconds: methodCall.values[1].asInt64()),
            );
            await _emitSeeked();
          }
        case 'OpenUri':
          if (methodCall.signature != DBusSignature('s')) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          await _controls.openUrl(methodCall.values.single.asString());
        default:
          return DBusMethodErrorResponse.unknownMethod();
      }
      return DBusMethodSuccessResponse();
    } on Exception catch (error) {
      DeveloperLogController.to.log('MPRIS request failed: $error');
      return DBusMethodErrorResponse.failed(error.toString());
    }
  }

  Future<void> _setPlaying(bool playing) async {
    if (_video.currentVideo.value == null ||
        _video.isVideoPlaying.value == playing) {
      return;
    }
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      if (playing) {
        await _video.videoPlayerController.player.play();
      } else {
        await _video.videoPlayerController.player.pause();
      }
    } else if (playing) {
      await NativePlaybackBackendController.to.play();
    } else {
      await NativePlaybackBackendController.to.pause();
    }
  }

  Future<void> _emitSeeked() async {
    final position = _controls.videoPosition.value?.inMicroseconds ?? 0;
    await emitSignal(playerInterface, 'Seeked', [DBusInt64(position)]);
  }

  Future<void> emitPlaybackProperties() async {
    if (client == null) return;
    try {
      final properties = _playerProperties();
      await emitPropertiesChanged(
        playerInterface,
        changedProperties: {
          'PlaybackStatus': properties['PlaybackStatus']!,
          'Metadata': properties['Metadata']!,
          'CanPlay': properties['CanPlay']!,
          'CanPause': properties['CanPause']!,
          'CanSeek': properties['CanSeek']!,
        },
      );
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not publish MPRIS player state: $error',
      );
    }
  }

  Future<void> emitPlayerProperties() async {
    if (client == null) return;
    try {
      final properties = _playerProperties();
      await emitPropertiesChanged(
        playerInterface,
        changedProperties: {
          'Rate': properties['Rate']!,
          'Volume': properties['Volume']!,
        },
      );
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not publish MPRIS audio/player state: $error',
      );
    }
  }

  @override
  Future<DBusMethodResponse> setProperty(
    String interface,
    String name,
    DBusValue value,
  ) async {
    try {
      if (interface != playerInterface) {
        return DBusMethodErrorResponse.unknownInterface();
      }
      switch (name) {
        case 'Volume':
          if (value is! DBusDouble || value.value < 0 || value.value > 1) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          await VolumeController.to.updateVolume(value.value);
        case 'Rate':
          if (value is! DBusDouble || value.value < 0.25 || value.value > 2) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          PlaybackSpeedController.to.updateSpeed(value.value);
        case 'Shuffle':
          if (value is! DBusBoolean) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          await SettingsController.to.updateShufflePlayback(value.value);
        case 'LoopStatus':
          if (value is! DBusString) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          final repeatMode = switch (value.value) {
            'None' => PlaybackRepeatMode.off,
            'Track' => PlaybackRepeatMode.currentItem,
            'Playlist' => PlaybackRepeatMode.playlist,
            _ => null,
          };
          if (repeatMode == null) {
            return DBusMethodErrorResponse.invalidArgs();
          }
          await SettingsController.to.updatePlaybackRepeatMode(repeatMode);
        default:
          return DBusMethodErrorResponse.unknownProperty();
      }
      await emitPlaybackProperties();
      return DBusMethodSuccessResponse();
    } on Exception catch (error) {
      DeveloperLogController.to.log('MPRIS property update failed: $error');
      return DBusMethodErrorResponse.failed(error.toString());
    }
  }

  @override
  Future<DBusMethodResponse> getProperty(
    String interface,
    String name,
  ) async {
    final properties = switch (interface) {
      rootInterface => _rootProperties(),
      playerInterface => _playerProperties(),
      _ => null,
    };
    if (properties == null) return DBusMethodErrorResponse.unknownInterface();
    final property = properties[name];
    return property == null
        ? DBusMethodErrorResponse.unknownProperty()
        : DBusGetPropertyResponse(property);
  }

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async {
    final properties = switch (interface) {
      rootInterface => _rootProperties(),
      playerInterface => _playerProperties(),
      _ => null,
    };
    return properties == null
        ? DBusMethodErrorResponse.unknownInterface()
        : DBusGetAllPropertiesResponse(properties);
  }
}
