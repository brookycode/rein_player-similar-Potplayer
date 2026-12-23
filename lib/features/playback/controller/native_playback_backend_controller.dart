import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';

class NativePlaybackBackendController extends GetxController {
  static NativePlaybackBackendController get to => Get.find();

  static const MethodChannel _channel = MethodChannel('rein_player/backend');

  final RxBool isPlaying = false.obs;
  final RxBool completed = false.obs;
  final Rx<Duration?> position = Rx<Duration?>(null);
  final Rx<Duration?> duration = Rx<Duration?>(null);

  PlaybackBackendKind _backend = PlaybackBackendKind.mpv;

  Future<void> setBackend(PlaybackBackendKind backend) async {
    _backend = backend;
    await _channel.invokeMethod('setBackend', backend.name);
  }

  Future<void> open(String location) async {
    await _channel.invokeMethod('open', {
      'backend': _backend.name,
      'location': location,
    });
  }

  Future<void> play() async {
    await _channel.invokeMethod('play');
    isPlaying.value = true;
  }

  Future<void> pause() async {
    await _channel.invokeMethod('pause');
    isPlaying.value = false;
  }

  Future<void> stop() async {
    await _channel.invokeMethod('stop');
    isPlaying.value = false;
  }

  Future<void> seek(double seconds) async {
    await _channel.invokeMethod('seek', seconds);
  }

  Future<void> setVolume(double volume) async {
    await _channel.invokeMethod('setVolume', volume);
  }

  Future<void> setBrightness(double value) async {
    await _channel.invokeMethod('setBrightness', value);
  }

  Future<void> setContrast(double value) async {
    await _channel.invokeMethod('setContrast', value);
  }

  Future<void> setSaturation(double value) async {
    await _channel.invokeMethod('setSaturation', value);
  }

  Future<void> setHue(double value) async {
    await _channel.invokeMethod('setHue', value);
  }
}
