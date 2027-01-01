enum SubtitleDocumentFormat { srt, webvtt, ass, ssa }

extension SubtitleDocumentFormatFromPath on SubtitleDocumentFormat {
  String get extension => switch (this) {
    SubtitleDocumentFormat.srt => 'srt',
    SubtitleDocumentFormat.webvtt => 'vtt',
    SubtitleDocumentFormat.ass => 'ass',
    SubtitleDocumentFormat.ssa => 'ssa',
  };

  static SubtitleDocumentFormat fromPath(String path) {
    final extension = path.split('.').last.toLowerCase();
    return switch (extension) {
      'srt' => SubtitleDocumentFormat.srt,
      'vtt' => SubtitleDocumentFormat.webvtt,
      'ass' => SubtitleDocumentFormat.ass,
      'ssa' => SubtitleDocumentFormat.ssa,
      _ => throw const FormatException('Unsupported subtitle format.'),
    };
  }
}

class SubtitleCue {
  SubtitleCue._timed({
    required this.startMilliseconds,
    required this.endMilliseconds,
    required this.text,
    required List<String> this._leadingLines,
    required String this._timingPrefix,
    required String this._timingArrow,
    required String this._timingSuffix,
    required String this._startTimestampTemplate,
    required String this._endTimestampTemplate,
  }) : _dialoguePrefix = '',
       _fieldsBeforeText = null,
       _startFieldIndex = 0,
       _endFieldIndex = 0;

  SubtitleCue._ass({
    required this.startMilliseconds,
    required this.endMilliseconds,
    required this.text,
    required this._dialoguePrefix,
    required List<String> this._fieldsBeforeText,
    required this._startFieldIndex,
    required this._endFieldIndex,
  }) : _leadingLines = null,
       _timingPrefix = null,
       _timingArrow = null,
       _timingSuffix = null,
       _startTimestampTemplate = null,
       _endTimestampTemplate = null;

  final List<String>? _leadingLines;
  final String? _timingPrefix;
  final String? _timingArrow;
  final String? _timingSuffix;
  final String? _startTimestampTemplate;
  final String? _endTimestampTemplate;
  final String _dialoguePrefix;
  final List<String>? _fieldsBeforeText;
  final int _startFieldIndex;
  final int _endFieldIndex;

  int startMilliseconds;
  int endMilliseconds;
  String text;

  String _serialize(String lineEnding) {
    if (_fieldsBeforeText != null) {
      final fields = List<String>.of(_fieldsBeforeText);
      fields[_startFieldIndex] = _replaceFieldValue(
        fields[_startFieldIndex],
        _formatAssTimestamp(startMilliseconds),
      );
      fields[_endFieldIndex] = _replaceFieldValue(
        fields[_endFieldIndex],
        _formatAssTimestamp(endMilliseconds),
      );
      return '$_dialoguePrefix${fields.join(',')},$text';
    }

    final lines = <String>[
      ..._leadingLines!,
      '$_timingPrefix'
          '${_formatTimedTimestamp(startMilliseconds, _startTimestampTemplate!)}'
          '$_timingArrow'
          '${_formatTimedTimestamp(endMilliseconds, _endTimestampTemplate!)}'
          '$_timingSuffix',
      ...text.split('\n'),
    ];
    return lines.join(lineEnding);
  }

  static String _replaceFieldValue(String field, String value) {
    final match = RegExp(r'^(\s*)(.*?)(\s*)$').firstMatch(field)!;
    return '${match[1]}$value${match[3]}';
  }
}

class SubtitleDocument {
  SubtitleDocument._({
    required this.format,
    required this._parts,
    required this._lineEnding,
    required this._assFormatFields,
    required this._assInsertionIndex,
    required this._hadFinalNewline,
  });

  final SubtitleDocumentFormat format;
  final List<_SubtitleDocumentPart> _parts;
  final String _lineEnding;
  final List<String>? _assFormatFields;
  int? _assInsertionIndex;
  bool _hadFinalNewline;

  List<SubtitleCue> get cues => [
    for (final part in _parts)
      if (part is _SubtitleCuePart) part.cue,
  ];

  void shiftAllCues(int milliseconds) {
    final documentCues = cues;
    for (final cue in documentCues) {
      final start = cue.startMilliseconds + milliseconds;
      final end = cue.endMilliseconds + milliseconds;
      if (start < 0 || end < start) {
        throw const FormatException(
          'The shift would create an invalid cue time range.',
        );
      }
    }
    for (final cue in documentCues) {
      cue
        ..startMilliseconds += milliseconds
        ..endMilliseconds += milliseconds;
    }
  }

  static SubtitleDocument parse(
    String contents, {
    required SubtitleDocumentFormat format,
  }) {
    final lineEnding = contents.contains('\r\n') ? '\r\n' : '\n';
    if (format == SubtitleDocumentFormat.ass ||
        format == SubtitleDocumentFormat.ssa) {
      return _parseAss(contents, format, lineEnding);
    }
    return _parseTimedText(contents, format, lineEnding);
  }

  String serialize() {
    if (format == SubtitleDocumentFormat.ass ||
        format == SubtitleDocumentFormat.ssa) {
      final text = _parts
          .map((part) => part.serialize(_lineEnding))
          .join(_lineEnding);
      return _hadFinalNewline ? '$text$_lineEnding' : text;
    }
    return _parts.map((part) => part.serialize(_lineEnding)).join();
  }

  SubtitleCue addCue() {
    final cue = _newCue();
    if (format == SubtitleDocumentFormat.ass ||
        format == SubtitleDocumentFormat.ssa) {
      final insertionIndex = _assInsertionIndex ?? _parts.length;
      _parts.insert(insertionIndex, _SubtitleCuePart(cue));
      _assInsertionIndex = insertionIndex + 1;
      return cue;
    }

    if (_parts.isNotEmpty &&
        _parts.last is _RawSubtitlePart &&
        (_parts.last as _RawSubtitlePart).text.trim().isEmpty) {
      _parts.removeLast();
    }
    if (_parts.isNotEmpty) {
      _parts.add(_RawSubtitlePart('$_lineEnding$_lineEnding'));
    }
    _parts.add(_SubtitleCuePart(cue));
    _hadFinalNewline = false;
    return cue;
  }

  void removeCue(SubtitleCue cue) {
    final index = _parts.indexWhere(
      (part) => part is _SubtitleCuePart && identical(part.cue, cue),
    );
    if (index < 0) return;
    _parts.removeAt(index);
    if (format == SubtitleDocumentFormat.ass ||
        format == SubtitleDocumentFormat.ssa) {
      if (_assInsertionIndex != null && index < _assInsertionIndex!) {
        _assInsertionIndex = _assInsertionIndex! - 1;
      }
      return;
    }
    if (index > 0 &&
        _parts[index - 1] is _RawSubtitlePart &&
        (_parts[index - 1] as _RawSubtitlePart).text.trim().isEmpty) {
      _parts.removeAt(index - 1);
    } else if (index < _parts.length &&
        _parts[index] is _RawSubtitlePart &&
        (_parts[index] as _RawSubtitlePart).text.trim().isEmpty) {
      _parts.removeAt(index);
    }
  }

  SubtitleCue _newCue() {
    if (format != SubtitleDocumentFormat.ass &&
        format != SubtitleDocumentFormat.ssa) {
      return SubtitleCue._timed(
        startMilliseconds: 0,
        endMilliseconds: 2000,
        text: '',
        leadingLines: const [],
        timingPrefix: '',
        timingArrow: ' --> ',
        timingSuffix: '',
        startTimestampTemplate: format == SubtitleDocumentFormat.srt
            ? '00:00:00,000'
            : '00:00:00.000',
        endTimestampTemplate: format == SubtitleDocumentFormat.srt
            ? '00:00:00,000'
            : '00:00:00.000',
      );
    }

    final formatFields = _assFormatFields!;
    final textIndex = formatFields.indexOf('text');
    final startIndex = formatFields.indexOf('start');
    final endIndex = formatFields.indexOf('end');
    SubtitleCue? template;
    for (final part in _parts) {
      if (part is _SubtitleCuePart) {
        template = part.cue;
        break;
      }
    }
    final fields = template?._fieldsBeforeText != null
        ? List<String>.of(template!._fieldsBeforeText!)
        : [
            for (final field in formatFields.take(textIndex))
              _defaultAssFieldValue(field),
          ];
    fields[startIndex] = SubtitleCue._replaceFieldValue(
      fields[startIndex],
      '0:00:00.00',
    );
    fields[endIndex] = SubtitleCue._replaceFieldValue(
      fields[endIndex],
      '0:00:02.00',
    );
    return SubtitleCue._ass(
      startMilliseconds: 0,
      endMilliseconds: 2000,
      text: '',
      dialoguePrefix: template?._dialoguePrefix ?? 'Dialogue:',
      fieldsBeforeText: fields,
      startFieldIndex: startIndex,
      endFieldIndex: endIndex,
    );
  }

  static String _defaultAssFieldValue(String field) {
    return switch (field) {
      'layer' || 'marked' || 'marginl' || 'marginr' || 'marginv' => '0',
      'start' => '0:00:00.00',
      'end' => '0:00:02.00',
      'style' => 'Default',
      _ => '',
    };
  }

  static SubtitleDocument _parseTimedText(
    String contents,
    SubtitleDocumentFormat format,
    String lineEnding,
  ) {
    final parts = <_SubtitleDocumentPart>[];
    final separators = RegExp(r'(?:\r?\n[ \t]*){2,}');
    var cursor = 0;
    for (final match in separators.allMatches(contents)) {
      final block = contents.substring(cursor, match.start);
      if (block.isNotEmpty) {
        parts.add(
          _parseTimedBlock(block, format, lineEnding) ??
              _RawSubtitlePart(block),
        );
      }
      parts.add(_RawSubtitlePart(match.group(0)!));
      cursor = match.end;
    }
    final tail = contents.substring(cursor);
    if (tail.isNotEmpty) {
      parts.add(
        _parseTimedBlock(tail, format, lineEnding) ?? _RawSubtitlePart(tail),
      );
    }
    return SubtitleDocument._(
      format: format,
      parts: parts,
      lineEnding: lineEnding,
      assFormatFields: null,
      assInsertionIndex: null,
      hadFinalNewline: false,
    );
  }

  static _SubtitleCuePart? _parseTimedBlock(
    String block,
    SubtitleDocumentFormat format,
    String lineEnding,
  ) {
    final lines = block.replaceAll('\r\n', '\n').split('\n');
    final timingExpression = RegExp(
      r'^([ \t]*)((?:\d+:)?\d{1,2}:\d{2}[,.]\d{1,3})'
      r'([ \t]*-->[ \t]*)((?:\d+:)?\d{1,2}:\d{2}[,.]\d{1,3})(.*)$',
    );
    for (var index = 0; index < lines.length; index++) {
      final match = timingExpression.firstMatch(lines[index]);
      if (match == null) continue;
      final start = parseSubtitleTimestamp(match[2]!);
      final end = parseSubtitleTimestamp(match[4]!);
      if (start == null || end == null || end < start) return null;
      final cue = SubtitleCue._timed(
        startMilliseconds: start,
        endMilliseconds: end,
        text: lines.skip(index + 1).join('\n'),
        leadingLines: lines.take(index).toList(),
        timingPrefix: match[1]!,
        timingArrow: match[3]!,
        timingSuffix: match[5]!,
        startTimestampTemplate: match[2]!,
        endTimestampTemplate: match[4]!,
      );
      return _SubtitleCuePart(cue);
    }
    return null;
  }

  static SubtitleDocument _parseAss(
    String contents,
    SubtitleDocumentFormat format,
    String lineEnding,
  ) {
    final normalized = contents.replaceAll('\r\n', '\n');
    final hadFinalNewline = normalized.endsWith('\n');
    final lines = normalized.split('\n');
    if (hadFinalNewline) lines.removeLast();
    final parts = <_SubtitleDocumentPart>[];
    var inEvents = false;
    int? eventsInsertionIndex;
    List<String>? formatFields;
    for (final line in lines) {
      final section = RegExp(r'^\s*\[([^\]]+)\]\s*$').firstMatch(line);
      if (section != null) {
        if (inEvents) eventsInsertionIndex = parts.length;
        inEvents = section[1]!.trim().toLowerCase() == 'events';
        parts.add(_RawSubtitlePart(line));
        if (inEvents) eventsInsertionIndex = parts.length;
        continue;
      }
      if (inEvents && line.trimLeft().toLowerCase().startsWith('format:')) {
        final colon = line.indexOf(':');
        formatFields = line
            .substring(colon + 1)
            .split(',')
            .map((field) => field.trim().toLowerCase())
            .toList();
        parts.add(_RawSubtitlePart(line));
        eventsInsertionIndex = parts.length;
        continue;
      }
      if (inEvents && formatFields != null) {
        final cue = _parseAssDialogue(line, formatFields);
        if (cue != null) {
          parts.add(_SubtitleCuePart(cue));
          eventsInsertionIndex = parts.length;
          continue;
        }
      }
      parts.add(_RawSubtitlePart(line));
      if (inEvents) eventsInsertionIndex = parts.length;
    }
    final required = {'start', 'end', 'text'};
    if (formatFields == null ||
        !required.every(formatFields.contains) ||
        formatFields.indexOf('text') != formatFields.length - 1) {
      throw const FormatException(
        'ASS/SSA needs an [Events] Format line with Start, End, and Text last.',
      );
    }
    return SubtitleDocument._(
      format: format,
      parts: parts,
      lineEnding: lineEnding,
      assFormatFields: formatFields,
      assInsertionIndex: eventsInsertionIndex,
      hadFinalNewline: hadFinalNewline,
    );
  }

  static SubtitleCue? _parseAssDialogue(
    String line,
    List<String> formatFields,
  ) {
    final dialogue = RegExp(
      r'^(\s*Dialogue\s*:)(.*)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (dialogue == null) return null;
    final textIndex = formatFields.indexOf('text');
    final startIndex = formatFields.indexOf('start');
    final endIndex = formatFields.indexOf('end');
    if (textIndex <= 0 ||
        startIndex < 0 ||
        endIndex < 0 ||
        startIndex >= textIndex ||
        endIndex >= textIndex) {
      return null;
    }
    final payload = dialogue[2]!;
    final fields = <String>[];
    var cursor = 0;
    for (var index = 0; index < textIndex; index++) {
      final comma = payload.indexOf(',', cursor);
      if (comma < 0) return null;
      fields.add(payload.substring(cursor, comma));
      cursor = comma + 1;
    }
    final start = _parseAssTimestamp(fields[startIndex].trim());
    final end = _parseAssTimestamp(fields[endIndex].trim());
    if (start == null || end == null || end < start) return null;
    return SubtitleCue._ass(
      startMilliseconds: start,
      endMilliseconds: end,
      text: payload.substring(cursor),
      dialoguePrefix: dialogue[1]!,
      fieldsBeforeText: fields,
      startFieldIndex: startIndex,
      endFieldIndex: endIndex,
    );
  }
}

sealed class _SubtitleDocumentPart {
  String serialize(String lineEnding);
}

class _RawSubtitlePart extends _SubtitleDocumentPart {
  _RawSubtitlePart(this.text);

  final String text;

  @override
  String serialize(String lineEnding) => text;
}

class _SubtitleCuePart extends _SubtitleDocumentPart {
  _SubtitleCuePart(this.cue);

  final SubtitleCue cue;

  @override
  String serialize(String lineEnding) => cue._serialize(lineEnding);
}

int? parseSubtitleTimestamp(String value) {
  final parts = value.replaceAll(',', '.').split(':');
  if (parts.length != 2 && parts.length != 3) return null;
  final hours = parts.length == 3 ? int.tryParse(parts[0]) : 0;
  final minutes = int.tryParse(parts[parts.length - 2]);
  final seconds = RegExp(r'^(\d{1,2})\.(\d{1,3})$').firstMatch(parts.last);
  if (hours == null ||
      minutes == null ||
      seconds == null ||
      minutes > 59 ||
      (parts.length == 3 && minutes > 59)) {
    return null;
  }
  final second = int.tryParse(seconds[1]!);
  final fraction = int.tryParse(seconds[2]!.padRight(3, '0'));
  if (second == null || fraction == null || second > 59) return null;
  return ((hours * 60 + minutes) * 60 + second) * 1000 + fraction;
}

int? _parseAssTimestamp(String value) {
  final match = RegExp(r'^(\d+):([0-5]\d):([0-5]\d)\.(\d{1,2})$')
      .firstMatch(value);
  if (match == null) return null;
  final hours = int.tryParse(match[1]!);
  final minutes = int.tryParse(match[2]!);
  final seconds = int.tryParse(match[3]!);
  final centiseconds = int.tryParse(match[4]!.padRight(2, '0'));
  if (hours == null ||
      minutes == null ||
      seconds == null ||
      centiseconds == null) {
    return null;
  }
  return ((hours * 60 + minutes) * 60 + seconds) * 1000 + centiseconds * 10;
}

String _formatTimedTimestamp(int milliseconds, String template) {
  final hours = milliseconds ~/ 3600000;
  final minutes = (milliseconds ~/ 60000) % 60;
  final seconds = (milliseconds ~/ 1000) % 60;
  final fractionDigits = template.split(RegExp(r'[,.]')).last.length;
  final separator = template.contains(',') ? ',' : '.';
  final fraction =
      (milliseconds % 1000) ~/
      (fractionDigits == 1
          ? 100
          : fractionDigits == 2
          ? 10
          : 1);
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  final time = template.split(separator).first;
  final formattedTime = time.split(':').length == 2
      ? '${twoDigits(minutes)}:${twoDigits(seconds)}'
      : '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
  return '$formattedTime$separator'
      '${fraction.toString().padLeft(fractionDigits, '0')}';
}

String _formatAssTimestamp(int milliseconds) {
  final hours = milliseconds ~/ 3600000;
  final minutes = (milliseconds ~/ 60000) % 60;
  final seconds = (milliseconds ~/ 1000) % 60;
  final centiseconds = (milliseconds % 1000) ~/ 10;
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}.'
      '${twoDigits(centiseconds)}';
}
