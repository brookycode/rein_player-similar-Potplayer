import 'dart:convert';
import 'dart:io';

enum SubtitleProviderApi {
  openSubtitles,
  config,
}

class SubtitleProviderApiConfig {
  final SubtitleProviderApi provider;
  final String apiKey;
  final String endpoint;
  final String username;
  final String password;

  const SubtitleProviderApiConfig({
    this.provider = SubtitleProviderApi.openSubtitles,
    this.apiKey = '',
    this.endpoint = 'https://api.opensubtitles.com/api/v1',
    this.username = '',
    this.password = '',
  });
}

class SubtitleProviderSearchResult {
  final String id;
  final String name;
  final String language;
  final String fileName;
  final Map<String, dynamic> raw;

  const SubtitleProviderSearchResult({
    required this.id,
    required this.name,
    required this.language,
    required this.fileName,
    required this.raw,
  });
}

class SubtitleProviderApiService {
  Future<dynamic> _send(
    String method,
    Uri uri,
    SubtitleProviderApiConfig config, {
    Object? body,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.openUrl(method, uri);
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (config.apiKey.isNotEmpty) {
        request.headers.set('Api-Key', config.apiKey);
      }
      if (body != null) {
        request.write(jsonEncode(body));
      }
      final response = await request.close();
      final text = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Provider API failed (${response.statusCode}): $text',
        );
      }
      return text.isEmpty ? null : jsonDecode(text);
    } finally {
      client.close(force: true);
    }
  }

  Future<List<SubtitleProviderSearchResult>> search({
    required String title,
    required String language,
    required SubtitleProviderApiConfig config,
  }) async {
    if (config.provider != SubtitleProviderApi.openSubtitles ||
        config.apiKey.isEmpty) {
      throw const HttpException(
        'OpenSubtitles API key is required for automatic search.',
      );
    }
    final uri = Uri.parse(
      '${config.endpoint}/subtitles',
    ).replace(queryParameters: {
      'query': title,
      'languages': language.isEmpty ? 'en' : language,
    });
    final response = await _send('GET', uri, config);
    if (response is! Map) return [];
    final data = response['data'];
    if (data is! List) return [];
    return data
        .map<SubtitleProviderSearchResult>((item) {
          final map = item as Map;
          final attributes = map['attributes'] as Map?;
          final files = attributes?['files'] as List?;
          final firstFile =
              files?.isNotEmpty == true ? files!.first as Map : null;
          return SubtitleProviderSearchResult(
            id: firstFile?['file_id']?.toString() ??
                attributes?['id']?.toString() ??
                '',
            name: attributes?['release']?.toString() ??
                attributes?['title']?.toString() ??
                '',
            language: attributes?['language']?.toString() ?? '',
            fileName: firstFile?['file_name']?.toString() ?? '',
            raw: Map<String, dynamic>.from(map),
          );
        })
        .where((result) => result.id.isNotEmpty)
        .toList();
  }

  Future<String> download({
    required String fileId,
    required SubtitleProviderApiConfig config,
  }) async {
    if (config.provider != SubtitleProviderApi.openSubtitles ||
        config.apiKey.isEmpty) {
      throw const HttpException(
        'OpenSubtitles API key is required for automatic download.',
      );
    }
    final response = await _send(
      'POST',
      Uri.parse('${config.endpoint}/download'),
      config,
      body: {'file_id': int.tryParse(fileId) ?? fileId},
    );
    if (response is! Map) {
      throw const HttpException('Provider returned an invalid response.');
    }
    final link = response['link']?.toString();
    if (link == null || link.isEmpty) {
      throw const HttpException(
          'Provider response did not contain a download link.');
    }
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(link));
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Subtitle download failed (${response.statusCode})',
        );
      }
      return await utf8.decoder.bind(response).join();
    } finally {
      client.close(force: true);
    }
  }

  Future<void> upload({
    required String subtitlePath,
    required String movieHash,
    required String movieName,
    required String language,
    required SubtitleProviderApiConfig config,
  }) async {
    if (config.provider != SubtitleProviderApi.openSubtitles ||
        config.apiKey.isEmpty) {
      throw const HttpException(
        'OpenSubtitles API key is required for automatic upload.',
      );
    }

    final file = File(subtitlePath);
    if (!await file.exists()) {
      throw FileSystemException('Subtitle file missing', subtitlePath);
    }
    final bytes = await file.readAsBytes();
    final boundary = 'reinplayer-${DateTime.now().millisecondsSinceEpoch}';
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('${config.endpoint}/subtitles'),
      );
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('Api-Key', config.apiKey);
      request.headers.contentType = ContentType(
        'multipart',
        'form-data',
        parameters: {'boundary': boundary},
      );
      final fields = <String, String>{
        'moviehash': movieHash,
        'moviename': movieName,
        'sub_languageid': language.isEmpty ? 'eng' : language,
      };
      for (final entry in fields.entries) {
        request.write('--$boundary\r\n');
        request.write(
          'Content-Disposition: form-data; name="${entry.key}"\r\n\r\n',
        );
        request.write('${entry.value}\r\n');
      }
      request.write('--$boundary\r\n');
      request.write(
        'Content-Disposition: form-data; name="sub_file"; '
        'filename="${file.uri.pathSegments.last}"\r\n',
      );
      request.write(
        'Content-Type: application/x-subrip\r\n\r\n',
      );
      request.add(bytes);
      request.write('\r\n--$boundary--\r\n');

      final response = await request.close();
      final text = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Subtitle upload failed (${response.statusCode}): $text',
        );
      }
    } finally {
      client.close(force: true);
    }
  }
}
