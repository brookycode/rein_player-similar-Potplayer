import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/subtitles/subtitle_provider_api_service.dart';

void main() {
  test('OpenSubtitles API config requires an API key for search', () async {
    await expectLater(
      SubtitleProviderApiService().search(
        title: 'Example',
        language: 'en',
        config: const SubtitleProviderApiConfig(
          apiKey: '',
        ),
      ),
      throwsA(isA<HttpException>()),
    );
  });

  test('OpenSubtitles API config stores endpoint and key', () {
    const config = SubtitleProviderApiConfig(
      apiKey: 'test-key',
      endpoint: 'https://api.opensubtitles.com/api/v1',
    );

    expect(config.apiKey, 'test-key');
    expect(
      config.endpoint,
      'https://api.opensubtitles.com/api/v1',
    );
  });
}
