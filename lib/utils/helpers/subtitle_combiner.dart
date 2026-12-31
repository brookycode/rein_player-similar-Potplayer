class RpSubtitleCombiner {
  RpSubtitleCombiner._();

  static String combine(List<String> subtitleFiles) {
    final cues = <_SubtitleCue>[];
    for (final contents in subtitleFiles) {
      final normalized =
          contents.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      cues.addAll(_isAssOrSsa(normalized)
          ? _parseAssOrSsa(normalized)
          : _parseSrtOrWebVtt(normalized));
    }

    if (cues.isEmpty) {
      throw const FormatException(
        'No valid SRT, WebVTT, ASS, or SSA subtitle cues found.',
      );
    }
    cues.sort((left, right) {
      final byStart = left.start.compareTo(right.start);
      return byStart == 0 ? left.end.compareTo(right.end) : byStart;
    });

    return cues.indexed.map((entry) {
      final (index, cue) = entry;
      return '${index + 1}\n'
          '${_formatTimestamp(cue.start)} --> ${_formatTimestamp(cue.end)}\n'
          '${cue.text}';
    }).join('\n\n');
  }

  static bool _isAssOrSsa(String contents) {
    var inEvents = false;
    for (final line in contents.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        inEvents = trimmed.toLowerCase() == '[events]';
      } else if (inEvents && trimmed.toLowerCase().startsWith('dialogue:')) {
        return true;
      }
    }
    return false;
  }

  static List<_SubtitleCue> _parseSrtOrWebVtt(String contents) {
    final cues = <_SubtitleCue>[];
    for (final block in contents.split(RegExp(r'\n\s*\n'))) {
      final lines = block.split('\n').map((line) => line.trimRight()).toList();
      final timingIndex = lines.indexWhere((line) => line.contains('-->'));
      if (timingIndex < 0 || timingIndex + 1 >= lines.length) continue;

      final timing = lines[timingIndex].split('-->');
      if (timing.length != 2) continue;
      final start = _parseTimestamp(timing[0].trim());
      final end = _parseTimestamp(timing[1].trim().split(RegExp(r'\s+')).first);
      final text = lines.skip(timingIndex + 1).join('\n').trim();
      if (start == null || end == null || end < start || text.isEmpty) {
        continue;
      }
      cues.add(_SubtitleCue(start, end, text));
    }
    return cues;
  }

  static List<_SubtitleCue> _parseAssOrSsa(String contents) {
    final cues = <_SubtitleCue>[];
    var inEvents = false;
    List<String>? eventFormat;
    for (final line in contents.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        inEvents = trimmed.toLowerCase() == '[events]';
        continue;
      }
      if (!inEvents) continue;

      if (trimmed.toLowerCase().startsWith('format:')) {
        eventFormat = trimmed
            .substring('format:'.length)
            .split(',')
            .map((field) => field.trim().toLowerCase())
            .toList();
        continue;
      }
      if (!trimmed.toLowerCase().startsWith('dialogue:') ||
          eventFormat == null) {
        continue;
      }

      final startIndex = eventFormat.indexOf('start');
      final endIndex = eventFormat.indexOf('end');
      final textIndex = eventFormat.indexOf('text');
      if (startIndex < 0 ||
          endIndex < 0 ||
          textIndex < 0 ||
          textIndex != eventFormat.length - 1) {
        continue;
      }

      final fields =
          trimmed.substring('dialogue:'.length).trimLeft().split(',');
      if (fields.length < eventFormat.length) continue;

      final start = _parseAssTimestamp(fields[startIndex].trim());
      final end = _parseAssTimestamp(fields[endIndex].trim());
      final text = _assTextToPlainText(fields.skip(textIndex).join(','));
      if (start == null || end == null || end < start || text.isEmpty) {
        continue;
      }
      cues.add(_SubtitleCue(start, end, text));
    }
    return cues;
  }

  static String _assTextToPlainText(String text) => text
          .replaceAll(RegExp(r'\{\\[^}]*\}'), '')
          .replaceAllMapped(RegExp(r'\\([Nnh])'), (match) {
        return switch (match[1]!.toLowerCase()) {
          'h' => ' ',
          _ => '\n',
        };
      }).trim();

  static int? _parseTimestamp(String value) {
    final match = RegExp(
      r'^(?:(\d+):)?(\d{2}):(\d{2})[,.](\d{1,3})$',
    ).firstMatch(value);
    if (match == null) return null;
    final hours = int.tryParse(match[1] ?? '0');
    final minutes = int.tryParse(match[2]!);
    final seconds = int.tryParse(match[3]!);
    final milliseconds = int.tryParse(match[4]!.padRight(3, '0'));
    if (hours == null ||
        minutes == null ||
        seconds == null ||
        milliseconds == null ||
        minutes > 59 ||
        seconds > 59) {
      return null;
    }
    return (((hours * 60) + minutes) * 60 + seconds) * 1000 + milliseconds;
  }

  static int? _parseAssTimestamp(String value) {
    final match =
        RegExp(r'^(\d+):(\d{2}):(\d{2})\.(\d{1,2})$').firstMatch(value);
    if (match == null) return null;
    final hours = int.tryParse(match[1]!);
    final minutes = int.tryParse(match[2]!);
    final seconds = int.tryParse(match[3]!);
    final centiseconds = int.tryParse(match[4]!.padRight(2, '0'));
    if (hours == null ||
        minutes == null ||
        seconds == null ||
        centiseconds == null ||
        minutes > 59 ||
        seconds > 59) {
      return null;
    }
    return (((hours * 60) + minutes) * 60 + seconds) * 1000 + centiseconds * 10;
  }

  static String _formatTimestamp(int milliseconds) {
    final hours = milliseconds ~/ 3600000;
    final minutes = (milliseconds ~/ 60000) % 60;
    final seconds = (milliseconds ~/ 1000) % 60;
    final fraction = milliseconds % 1000;
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(hours)}:${twoDigits(minutes)}:'
        '${twoDigits(seconds)},${fraction.toString().padLeft(3, '0')}';
  }
}

class _SubtitleCue {
  const _SubtitleCue(this.start, this.end, this.text);

  final int start;
  final int end;
  final String text;
}
