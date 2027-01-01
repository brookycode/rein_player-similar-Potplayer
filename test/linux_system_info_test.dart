import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_system_info.dart';

void main() {
  test('parses ffprobe format and stream metadata', () {
    const output = '''
{
  "streams": [
    {
      "index": 0,
      "codec_name": "h264",
      "codec_type": "video",
      "profile": "Main",
      "width": 1920,
      "height": 1080,
      "bit_rate": "8000000"
    },
    {
      "index": 1,
      "codec_name": "aac",
      "codec_type": "audio",
      "sample_rate": "48000",
      "channels": 2,
      "channel_layout": "stereo",
      "bit_rate": "128000",
      "tags": {"language": "eng", "title": "English"}
    }
  ],
  "format": {
    "format_name": "matroska,webm",
    "format_long_name": "Matroska / WebM",
    "duration": "125.5",
    "bit_rate": "8128000",
    "nb_streams": 2
  }
}
''';

    final info = LinuxMediaInfoSnapshot.parseJson(output);
    expect(info.formatName, 'matroska,webm');
    expect(info.formatLongName, 'Matroska / WebM');
    expect(info.duration?.inSeconds, 125);
    expect(info.formatDuration(), '02:05');
    expect(info.bitRate, 8128000);
    expect(info.streamCount, 2);
    expect(info.streams, hasLength(2));
    expect(info.streams[0].width, 1920);
    expect(info.streams[0].height, 1080);
    expect(info.streams[1].language, 'eng');
    expect(info.streams[1].channels, 2);
  });

  test('rejects invalid ffprobe metadata', () {
    expect(
      () => LinuxMediaInfoSnapshot.parseJson('[]'),
      throwsA(isA<FormatException>()),
    );
  });
}
