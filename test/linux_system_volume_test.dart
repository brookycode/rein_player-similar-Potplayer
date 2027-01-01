import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_system_volume.dart';

void main() {
  test('parses all channel levels from pactl output', () {
    expect(
      LinuxSystemVolume.parseChannelVolumes(
        'Volume: front-left: 32768 / 50% / -18.06 dB, '
        'front-right: 45875 / 70% / -9.29 dB',
      ),
      [50, 70],
    );
  });

  test(
    'sets system volume while preserving relative channel balance',
    () async {
      final calls = <List<String>>[];
      final volume = LinuxSystemVolume(
        runProcess: (executable, arguments) async {
          calls.add([executable, ...arguments]);
          if (arguments.first == 'get-sink-volume') {
            return ProcessResult(
              1,
              0,
              'Volume: front-left: 32768 / 50%, front-right: 45875 / 70%',
              '',
            );
          }
          return ProcessResult(1, 0, '', '');
        },
      );

      await volume.setPercent(30);

      expect(calls, [
        ['pactl', 'get-sink-volume', '@DEFAULT_SINK@'],
        ['pactl', 'set-sink-volume', '@DEFAULT_SINK@', '25%', '35%'],
      ]);
    },
  );

  test('increasing system volume preserves relative channel levels', () async {
    final calls = <List<String>>[];
    final volume = LinuxSystemVolume(
      runProcess: (executable, arguments) async {
        calls.add([executable, ...arguments]);
        if (arguments.first == 'get-sink-volume') {
          return ProcessResult(
            1,
            0,
            'front-left: 1 / 40% / 0.00 dB\n'
                'front-right: 1 / 60% / 0.00 dB\n',
            '',
          );
        }
        return ProcessResult(1, 0, '', '');
      },
    );

    await volume.increasePercent(5);

    expect(calls, [
      ['pactl', 'get-sink-volume', '@DEFAULT_SINK@'],
      ['pactl', 'set-sink-volume', '@DEFAULT_SINK@', '44%', '66%'],
    ]);
  });

  test(
    'system volume increase does not lower a sink already at its cap',
    () async {
      final calls = <List<String>>[];
      final volume = LinuxSystemVolume(
        runProcess: (executable, arguments) async {
          calls.add([executable, ...arguments]);
          return ProcessResult(
            1,
            0,
            'front-left: 1 / 100% / 0.00 dB\n'
                'front-right: 1 / 100% / 0.00 dB\n',
            '',
          );
        },
      );

      await volume.increasePercent(5);

      expect(calls, [
        ['pactl', 'get-sink-volume', '@DEFAULT_SINK@'],
      ]);
    },
  );

  test('rejects malformed volume output and out-of-range values', () async {
    expect(
      () => LinuxSystemVolume.parseChannelVolumes('Volume: unavailable'),
      throwsFormatException,
    );
    final volume = LinuxSystemVolume(
      runProcess: (_, _) async => ProcessResult(1, 0, '', ''),
    );
    await expectLater(volume.setPercent(-1), throwsRangeError);
  });
}
