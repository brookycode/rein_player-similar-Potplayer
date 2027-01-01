class AssSubtitleTextTranslation {
  AssSubtitleTextTranslation._({
    required this.text,
    required this._protectedTokens,
  });

  static final _formattingPattern = RegExp(r'\{[^}]*\}|\\[Nnh]');

  final String text;
  final Map<String, String> _protectedTokens;

  bool get hasTranslatableText {
    var plainText = text;
    for (final token in _protectedTokens.keys) {
      plainText = plainText.replaceAll(token, '');
    }
    return plainText.trim().isNotEmpty;
  }

  factory AssSubtitleTextTranslation.protect(
    String text, {
    required int cueIndex,
  }) {
    var prefix = 'RP_SUBTITLE_TAG_${cueIndex}_';
    while (text.contains(prefix)) {
      prefix = '_$prefix';
    }
    final tokens = <String, String>{};
    final protectedText = text.replaceAllMapped(_formattingPattern, (match) {
      final token = '$prefix${tokens.length}_END';
      tokens[token] = match[0]!;
      return token;
    });
    return AssSubtitleTextTranslation._(
      text: protectedText,
      protectedTokens: tokens,
    );
  }

  String restore(String translatedText) {
    var restored = translatedText;
    var previousTokenPosition = -1;
    for (final entry in _protectedTokens.entries) {
      final tokenPosition = restored.indexOf(entry.key);
      if (tokenPosition <= previousTokenPosition ||
          restored.split(entry.key).length != 2) {
        throw const FormatException(
          'The translation changed ASS formatting markers; the subtitle was not saved.',
        );
      }
      previousTokenPosition = tokenPosition;
      restored = restored.replaceFirst(entry.key, entry.value);
    }
    return restored;
  }
}
