import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:path/path.dart' as p;

class LinuxDvbEpgEvent {
  const LinuxDvbEpgEvent({
    required this.serviceId,
    required this.eventId,
    required this.title,
    required this.description,
    required this.language,
    required this.startsAt,
    required this.duration,
    this.contentDescriptorCodes = const [],
    this.parentalRatings = const [],
  });

  final int serviceId;
  final int eventId;
  final String title;
  final String description;
  final String language;
  final DateTime startsAt;
  final Duration duration;
  final List<int> contentDescriptorCodes;
  final List<String> parentalRatings;

  DateTime get endsAt => startsAt.add(duration);

  String get key => '$serviceId:$eventId:${startsAt.millisecondsSinceEpoch}';

  @override
  bool operator ==(Object other) =>
      other is LinuxDvbEpgEvent &&
      other.serviceId == serviceId &&
      other.eventId == eventId &&
      other.title == title &&
      other.description == description &&
      other.language == language &&
      other.startsAt == startsAt &&
      other.duration == duration &&
      _sameList(other.contentDescriptorCodes, contentDescriptorCodes) &&
      _sameList(other.parentalRatings, parentalRatings);

  @override
  int get hashCode => Object.hash(
    serviceId,
    eventId,
    title,
    description,
    language,
    startsAt,
    duration,
    Object.hashAll(contentDescriptorCodes),
    Object.hashAll(parentalRatings),
  );
}

bool _sameList<T>(List<T> left, List<T> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) return false;
  }
  return true;
}

class _DvbExtendedEventDescriptor {
  const _DvbExtendedEventDescriptor({
    required this.number,
    required this.lastNumber,
    required this.language,
    required this.items,
    required this.text,
  });

  final int number;
  final int lastNumber;
  final String language;
  final List<String> items;
  final String text;
}

class LinuxDvbEitParser {
  static const packetSize = 188;
  static const eitPid = 0x12;
  static const maximumSectionSize = 4096;

  Uint8List _pendingBytes = Uint8List(0);
  final List<int> _sectionBytes = [];
  final Map<String, LinuxDvbEpgEvent> _events = {};

  List<LinuxDvbEpgEvent> add(List<int> bytes) {
    if (bytes.isEmpty) return const [];
    final data = Uint8List(_pendingBytes.length + bytes.length)
      ..setRange(0, _pendingBytes.length, _pendingBytes)
      ..setRange(
        _pendingBytes.length,
        _pendingBytes.length + bytes.length,
        bytes,
      );
    var offset = 0;
    final newEvents = <LinuxDvbEpgEvent>[];
    while (offset + packetSize <= data.length) {
      if (data[offset] != 0x47) {
        final nextSync = data.indexOf(0x47, offset + 1);
        if (nextSync < 0) {
          offset = data.length - math.min(packetSize - 1, data.length);
          break;
        }
        offset = nextSync;
        continue;
      }
      _parsePacket(data, offset, newEvents);
      offset += packetSize;
    }
    _pendingBytes = Uint8List.fromList(data.sublist(offset));
    return newEvents;
  }

  List<LinuxDvbEpgEvent> eventsForService(int serviceId) =>
      _events.values.where((event) => event.serviceId == serviceId).toList()
        ..sort((left, right) => left.startsAt.compareTo(right.startsAt));

  void _parsePacket(
    Uint8List packet,
    int offset,
    List<LinuxDvbEpgEvent> newEvents,
  ) {
    final byte1 = packet[offset + 1];
    final byte2 = packet[offset + 2];
    final pid = ((byte1 & 0x1f) << 8) | byte2;
    if (pid != eitPid || (byte1 & 0x80) != 0) return;

    final payloadControl = (packet[offset + 3] >> 4) & 0x03;
    if (payloadControl == 0 || payloadControl == 2) return;
    var payloadOffset = offset + 4;
    if (payloadControl == 3) {
      payloadOffset += 1 + packet[payloadOffset];
    }
    if (payloadOffset >= offset + packetSize) return;

    final payloadStart = (byte1 & 0x40) != 0;
    if (payloadStart) {
      final pointerLength = packet[payloadOffset++];
      if (payloadOffset + pointerLength > offset + packetSize) {
        _sectionBytes.clear();
        return;
      }
      if (_sectionBytes.isNotEmpty && pointerLength > 0) {
        _appendToPendingSection(
          packet,
          payloadOffset,
          payloadOffset + pointerLength,
          newEvents,
        );
      }
      _sectionBytes.clear();
      payloadOffset += pointerLength;
      _consumeNewSections(
        packet,
        payloadOffset,
        offset + packetSize,
        newEvents,
      );
    } else if (_sectionBytes.isNotEmpty) {
      _appendToPendingSection(
        packet,
        payloadOffset,
        offset + packetSize,
        newEvents,
      );
    }
  }

  void _appendToPendingSection(
    Uint8List packet,
    int start,
    int end,
    List<LinuxDvbEpgEvent> newEvents,
  ) {
    var offset = start;
    while (offset < end && _sectionBytes.isNotEmpty) {
      final expectedLength = _expectedSectionLength();
      final amount = expectedLength == null
          ? end - offset
          : math.min(end - offset, expectedLength - _sectionBytes.length);
      _sectionBytes.addAll(packet.sublist(offset, offset + amount));
      offset += amount;
      final length = _expectedSectionLength();
      if (length != null && _sectionBytes.length == length) {
        _parseSection(_sectionBytes, newEvents);
        _sectionBytes.clear();
      }
    }
  }

  void _consumeNewSections(
    Uint8List packet,
    int start,
    int end,
    List<LinuxDvbEpgEvent> newEvents,
  ) {
    var offset = start;
    while (offset < end) {
      if (packet[offset] == 0xff) return;
      if (end - offset < 3) {
        _sectionBytes.addAll(packet.sublist(offset, end));
        return;
      }
      final sectionLength =
          ((packet[offset + 1] & 0x0f) << 8) | packet[offset + 2];
      final totalLength = sectionLength + 3;
      if (totalLength < 3 || totalLength > maximumSectionSize) return;
      if (offset + totalLength > end) {
        _sectionBytes.addAll(packet.sublist(offset, end));
        return;
      }
      _parseSection(packet.sublist(offset, offset + totalLength), newEvents);
      offset += totalLength;
    }
  }

  int? _expectedSectionLength() {
    if (_sectionBytes.length < 3) return null;
    final sectionLength = ((_sectionBytes[1] & 0x0f) << 8) | _sectionBytes[2];
    final totalLength = sectionLength + 3;
    if (totalLength > maximumSectionSize) {
      _sectionBytes.clear();
      return null;
    }
    return totalLength;
  }

  void _parseSection(List<int> section, List<LinuxDvbEpgEvent> newEvents) {
    if (section.length < 18) return;
    final sectionLength = ((section[1] & 0x0f) << 8) | section[2];
    if (sectionLength != section.length - 3) {
      return;
    }
    if (!_hasValidCrc(section)) return;
    final tableId = section[0];
    if (tableId != 0x4e &&
        tableId != 0x4f &&
        (tableId < 0x50 || tableId > 0x6f)) {
      return;
    }
    if ((section[5] & 0x01) == 0) return;

    final serviceId = (section[3] << 8) | section[4];
    final eventsEnd = section.length - 4;
    var offset = 14;
    while (offset + 12 <= eventsEnd) {
      final eventId = (section[offset] << 8) | section[offset + 1];
      final startsAt = _parseStartTime(section, offset + 2);
      final duration = _parseDuration(section, offset + 7);
      final descriptorLength =
          ((section[offset + 10] & 0x0f) << 8) | section[offset + 11];
      final descriptorEnd = offset + 12 + descriptorLength;
      if (descriptorEnd > eventsEnd) return;

      var title = '';
      var description = '';
      var language = '';
      final extendedDescriptors = <_DvbExtendedEventDescriptor>[];
      final contentDescriptorCodes = <int>{};
      final parentalRatings = <String>{};
      var descriptorOffset = offset + 12;
      while (descriptorOffset + 2 <= descriptorEnd) {
        final tag = section[descriptorOffset];
        final length = section[descriptorOffset + 1];
        final bodyOffset = descriptorOffset + 2;
        final bodyEnd = bodyOffset + length;
        if (bodyEnd > descriptorEnd) break;
        if (tag == 0x4d && length >= 5) {
          language = ascii.decode(
            section.sublist(bodyOffset, bodyOffset + 3),
            allowInvalid: true,
          );
          final nameLength = section[bodyOffset + 3];
          final nameOffset = bodyOffset + 4;
          if (nameOffset + nameLength < bodyEnd) {
            title = _decodeDvbText(
              section.sublist(nameOffset, nameOffset + nameLength),
            );
            final textLength = section[nameOffset + nameLength];
            final textOffset = nameOffset + nameLength + 1;
            if (textOffset + textLength <= bodyEnd) {
              description = _decodeDvbText(
                section.sublist(textOffset, textOffset + textLength),
              );
            }
          }
        } else if (tag == 0x4e) {
          final extendedDescriptor = _parseExtendedEventDescriptor(
            section.sublist(bodyOffset, bodyEnd),
          );
          if (extendedDescriptor != null) {
            extendedDescriptors.add(extendedDescriptor);
          }
        } else if (tag == 0x54 && length.isEven) {
          for (var index = bodyOffset; index + 1 < bodyEnd; index += 2) {
            contentDescriptorCodes.add(section[index]);
          }
        } else if (tag == 0x55 && length % 4 == 0) {
          for (var index = bodyOffset; index + 3 < bodyEnd; index += 4) {
            final country = ascii
                .decode(section.sublist(index, index + 3), allowInvalid: true)
                .toUpperCase();
            final rating = section[index + 3];
            if (!RegExp(r'^[A-Z]{3}$').hasMatch(country) || rating > 0x0f) {
              continue;
            }
            parentalRatings.add(
              '$country:${rating == 0 ? 'unrated' : '${rating + 3}+'}',
            );
          }
        }
        descriptorOffset = bodyEnd;
      }

      if (startsAt != null && duration != null && title.trim().isNotEmpty) {
        final event = LinuxDvbEpgEvent(
          serviceId: serviceId,
          eventId: eventId,
          title: title.trim(),
          description: _combineEventDescription(
            description,
            language,
            extendedDescriptors,
          ),
          language: language,
          startsAt: startsAt,
          duration: duration,
          contentDescriptorCodes: contentDescriptorCodes.toList(),
          parentalRatings: parentalRatings.toList(),
        );
        if (_events[event.key] != event) {
          _events[event.key] = event;
          newEvents.add(event);
        }
      }
      offset = descriptorEnd;
    }

    if (_events.length > 4096) {
      final orderedEvents = _events.values.toList()
        ..sort((left, right) => left.startsAt.compareTo(right.startsAt));
      for (final event in orderedEvents.take(_events.length - 4096)) {
        _events.remove(event.key);
      }
    }
  }

  static _DvbExtendedEventDescriptor? _parseExtendedEventDescriptor(
    List<int> body,
  ) {
    if (body.length < 6) return null;
    final descriptorNumber = (body[0] >> 4) & 0x0f;
    final lastDescriptorNumber = body[0] & 0x0f;
    final language = ascii.decode(body.sublist(1, 4), allowInvalid: true);
    final itemsLength = body[4];
    final itemsEnd = 5 + itemsLength;
    if (itemsEnd >= body.length) return null;

    final items = <String>[];
    var offset = 5;
    while (offset < itemsEnd) {
      final descriptionLength = body[offset++];
      if (offset + descriptionLength >= itemsEnd) return null;
      final description = _decodeDvbText(
        body.sublist(offset, offset + descriptionLength),
      );
      offset += descriptionLength;
      final itemLength = body[offset++];
      if (offset + itemLength > itemsEnd) return null;
      final value = _decodeDvbText(body.sublist(offset, offset + itemLength));
      offset += itemLength;
      final item = description.trim().isEmpty
          ? value.trim()
          : value.trim().isEmpty
          ? description.trim()
          : '${description.trim()}: ${value.trim()}';
      if (item.isNotEmpty) items.add(item);
    }

    final textLength = body[itemsEnd];
    final textOffset = itemsEnd + 1;
    if (textOffset + textLength > body.length) return null;
    return _DvbExtendedEventDescriptor(
      number: descriptorNumber,
      lastNumber: lastDescriptorNumber,
      language: language,
      items: items,
      text: _decodeDvbText(body.sublist(textOffset, textOffset + textLength)),
    );
  }

  static String _combineEventDescription(
    String shortDescription,
    String shortLanguage,
    List<_DvbExtendedEventDescriptor> descriptors,
  ) {
    final descriptionParts = <String>[
      if (shortDescription.trim().isNotEmpty) shortDescription.trim(),
    ];
    if (descriptors.isNotEmpty) {
      final matchingLanguage = descriptors
          .where(
            (descriptor) =>
                descriptor.language.toLowerCase() ==
                shortLanguage.toLowerCase(),
          )
          .toList();
      final selectedLanguage = matchingLanguage.isNotEmpty
          ? matchingLanguage
          : descriptors;
      final lastNumber = selectedLanguage.first.lastNumber;
      final parts = <int, _DvbExtendedEventDescriptor>{};
      for (final descriptor in selectedLanguage) {
        if (descriptor.lastNumber == lastNumber) {
          parts[descriptor.number] = descriptor;
        }
      }
      final orderedParts = parts.values.toList()
        ..sort((left, right) => left.number.compareTo(right.number));
      for (final part in orderedParts) {
        descriptionParts
          ..addAll(part.items.where((item) => item.trim().isNotEmpty))
          ..addAll(part.text.trim().isEmpty ? const [] : [part.text.trim()]);
      }
    }
    return descriptionParts.join('\n');
  }

  static DateTime? _parseStartTime(List<int> section, int offset) {
    if (offset + 5 > section.length) return null;
    final mjd = (section[offset] << 8) | section[offset + 1];
    final hour = _decodeBcd(section[offset + 2]);
    final minute = _decodeBcd(section[offset + 3]);
    final second = _decodeBcd(section[offset + 4]);
    if (mjd == 0xffff ||
        hour == null ||
        hour > 23 ||
        minute == null ||
        minute > 59 ||
        second == null ||
        second > 59) {
      return null;
    }
    return DateTime.utc(
      1858,
      11,
      17,
    ).add(Duration(days: mjd, hours: hour, minutes: minute, seconds: second));
  }

  static Duration? _parseDuration(List<int> section, int offset) {
    if (offset + 3 > section.length) return null;
    final hours = _decodeBcd(section[offset]);
    final minutes = _decodeBcd(section[offset + 1]);
    final seconds = _decodeBcd(section[offset + 2]);
    if (hours == null ||
        hours > 99 ||
        minutes == null ||
        minutes > 59 ||
        seconds == null ||
        seconds > 59) {
      return null;
    }
    return Duration(hours: hours, minutes: minutes, seconds: seconds);
  }

  static int? _decodeBcd(int value) {
    final high = (value >> 4) & 0x0f;
    final low = value & 0x0f;
    if (high > 9 || low > 9) return null;
    return high * 10 + low;
  }

  static bool _hasValidCrc(List<int> section) {
    var crc = 0xffffffff;
    for (final byte in section.take(section.length - 4)) {
      crc ^= byte << 24;
      for (var bit = 0; bit < 8; bit++) {
        crc = (crc & 0x80000000) != 0
            ? ((crc << 1) ^ 0x04c11db7) & 0xffffffff
            : (crc << 1) & 0xffffffff;
      }
    }
    final expected =
        (section[section.length - 4] << 24) |
        (section[section.length - 3] << 16) |
        (section[section.length - 2] << 8) |
        section[section.length - 1];
    return crc == expected;
  }

  static String _decodeDvbText(List<int> bytes) {
    if (bytes.isEmpty) return '';
    final selector = bytes.first;
    if (selector == 0x15) {
      return utf8.decode(bytes.skip(1).toList(), allowMalformed: true);
    }
    if (selector == 0x11) {
      final chars = <int>[];
      for (var index = 1; index + 1 < bytes.length; index += 2) {
        chars.add((bytes[index] << 8) | bytes[index + 1]);
      }
      return String.fromCharCodes(chars);
    }
    if (selector == 0x0b ||
        (selector == 0x10 &&
            bytes.length >= 3 &&
            bytes[1] == 0 &&
            bytes[2] == 15)) {
      return _decodeIso885915(bytes.sublist(selector == 0x10 ? 3 : 1));
    }
    if (selector == 0x10 && bytes.length >= 3 && bytes[1] == 0) {
      final part = bytes[2];
      final payload = bytes.sublist(3);
      if (part == 1) return latin1.decode(payload);
      return _decodeUnsupportedDvbText(payload);
    }
    if (selector >= 0x01 && selector <= 0x0b) {
      return _decodeUnsupportedDvbText(bytes.sublist(1));
    }
    if (selector < 0x20) return _decodeUnsupportedDvbText(bytes.sublist(1));
    return _decodeIso6937(bytes);
  }

  static String _decodeUnsupportedDvbText(List<int> bytes) {
    return String.fromCharCodes(
      bytes.map((byte) => byte < 0x80 ? byte : 0xfffd),
    );
  }

  static String _decodeIso885915(List<int> bytes) {
    const replacements = {
      0xa4: 0x20ac,
      0xa6: 0x0160,
      0xa8: 0x0161,
      0xb4: 0x017d,
      0xb8: 0x017e,
      0xbc: 0x0152,
      0xbd: 0x0153,
      0xbe: 0x0178,
    };
    return String.fromCharCodes(
      bytes.map((byte) => replacements[byte] ?? byte),
    );
  }

  static String _decodeIso6937(List<int> bytes) {
    const combiningMarks = {
      0xc1: 0x0300,
      0xc2: 0x0301,
      0xc3: 0x0302,
      0xc4: 0x0303,
      0xc5: 0x0304,
      0xc6: 0x0306,
      0xc7: 0x0307,
      0xc8: 0x0308,
      0xca: 0x030a,
      0xcb: 0x0327,
      0xcd: 0x030b,
      0xce: 0x0328,
      0xcf: 0x030c,
    };
    final decoded = <int>[];
    for (var index = 0; index < bytes.length; index++) {
      final byte = bytes[index];
      final combiningMark = combiningMarks[byte];
      if (combiningMark != null) {
        if (index + 1 < bytes.length && bytes[index + 1] >= 0x20) {
          decoded
            ..add(bytes[++index])
            ..add(combiningMark);
        } else {
          decoded.add(0xfffd);
        }
      } else {
        decoded.add(byte);
      }
    }
    return String.fromCharCodes(decoded);
  }
}

class _DvbSegment {
  const _DvbSegment({
    required this.name,
    required this.sequence,
    required this.startSeconds,
    required this.endSeconds,
    required this.size,
  });

  final String name;
  final int sequence;
  final double startSeconds;
  final double endSeconds;
  final int size;

  double get durationSeconds => endSeconds - startSeconds;
}

Future<void> _terminateDvbProcess(Process process) async {
  process.kill(ProcessSignal.sigterm);
  try {
    await process.exitCode.timeout(const Duration(seconds: 3));
  } on TimeoutException {
    process.kill(ProcessSignal.sigkill);
    await process.exitCode.timeout(const Duration(seconds: 3));
  }
}

class LinuxDvbTimeshiftSession {
  LinuxDvbTimeshiftSession._({
    required this.adapter,
    required this.frontend,
    required this.channel,
    required this.serviceId,
    required this._workingDirectory,
    required this._server,
    required this._zapProcess,
    required this._ffmpegProcess,
  }) {
    _segmentManifestPath = p.join(_workingDirectory.path, 'segments.csv');
    _httpSubscription = _server.listen(
      (request) => unawaited(_serveRequest(request)),
    );
    _zapStdoutSubscription = _zapProcess.stdout.listen(
      _forwardTransportStream,
      onError: _handleFailure,
      onDone: _onZapOutputClosed,
    );
    _zapStderrSubscription = _zapProcess.stderr
        .transform(utf8.decoder)
        .listen(_appendZapError, onError: _handleFailure);
    _ffmpegStderrSubscription = _ffmpegProcess.stderr
        .transform(utf8.decoder)
        .listen(_appendFfmpegError, onError: _handleFailure);
    unawaited(_watchProcessExit(_zapProcess, 'dvbv5-zap'));
    unawaited(_watchProcessExit(_ffmpegProcess, 'ffmpeg'));
    _maintenanceTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(_refreshSegments()),
    );
  }

  static const maxBufferDuration = Duration(minutes: 60);
  static const maxBufferBytes = 2 * 1024 * 1024 * 1024;
  static const segmentDurationSeconds = 4;

  final int adapter;
  final int frontend;
  final String channel;
  final int serviceId;
  final Directory _workingDirectory;
  final HttpServer _server;
  final Process _zapProcess;
  final Process _ffmpegProcess;
  final LinuxDvbEitParser _eitParser = LinuxDvbEitParser();
  final StreamController<List<LinuxDvbEpgEvent>> _epgController =
      StreamController.broadcast();
  final List<_DvbSegment> _segments = [];
  late final String _segmentManifestPath;
  late final StreamSubscription<HttpRequest> _httpSubscription;
  late final StreamSubscription<List<int>> _zapStdoutSubscription;
  late final StreamSubscription<String> _zapStderrSubscription;
  late final StreamSubscription<String> _ffmpegStderrSubscription;
  late final Timer _maintenanceTimer;
  String _zapError = '';
  String _ffmpegError = '';
  String? _failure;
  bool _stopped = false;
  bool _refreshingSegments = false;
  Future<void>? _stopFuture;

  String get playbackUrl =>
      'http://${_server.address.address}:${_server.port}/playlist.m3u8';
  bool get isActive => !_stopped && _failure == null;
  String? get failure => _failure;
  Stream<List<LinuxDvbEpgEvent>> get epgUpdates => _epgController.stream;
  List<LinuxDvbEpgEvent> epgForService(int id) =>
      _eitParser.eventsForService(id);

  static Future<LinuxDvbTimeshiftSession> start({
    required int adapter,
    required int frontend,
    required String channelsFile,
    required String channel,
    required int serviceId,
  }) async {
    if (adapter < 0 || frontend < 0 || serviceId < 0 || serviceId > 0xffff) {
      throw ArgumentError('Invalid DVB adapter, frontend, or service ID.');
    }
    if (channel.trim().isEmpty || !await File(channelsFile).exists()) {
      throw ArgumentError('A DVB channel and saved channel file are required.');
    }
    final workingDirectory = await Directory.systemTemp.createTemp(
      'rein-dvb-timeshift-',
    );
    HttpServer? server;
    Process? zapProcess;
    Process? ffmpegProcess;
    LinuxDvbTimeshiftSession? session;
    try {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      zapProcess = await Process.start('dvbv5-zap', [
        '--adapter=$adapter',
        '--frontend=$frontend',
        '--channels=$channelsFile',
        '--output=-',
        '--record',
        '--all-pids',
        channel,
      ], runInShell: false);
      final manifestPath = p.join(workingDirectory.path, 'segments.csv');
      final segmentPattern = p.join(workingDirectory.path, 'segment-%08d.ts');
      ffmpegProcess = await Process.start('ffmpeg', [
        '-hide_banner',
        '-loglevel',
        'warning',
        '-f',
        'mpegts',
        '-i',
        'pipe:0',
        '-map',
        '0:p:$serviceId',
        '-c',
        'copy',
        '-f',
        'segment',
        '-segment_time',
        '$segmentDurationSeconds',
        '-segment_format',
        'mpegts',
        '-segment_list',
        manifestPath,
        '-segment_list_type',
        'csv',
        '-segment_list_size',
        '10000',
        segmentPattern,
      ], runInShell: false);
      session = LinuxDvbTimeshiftSession._(
        adapter: adapter,
        frontend: frontend,
        channel: channel,
        serviceId: serviceId,
        workingDirectory: workingDirectory,
        server: server,
        zapProcess: zapProcess,
        ffmpegProcess: ffmpegProcess,
      );
      await session._waitForFirstSegment();
      return session;
    } catch (error) {
      if (session != null) {
        await session.stop();
      } else {
        if (zapProcess != null) await _terminateDvbProcess(zapProcess);
        if (ffmpegProcess != null) await _terminateDvbProcess(ffmpegProcess);
        await server?.close(force: true);
        if (await workingDirectory.exists()) {
          await workingDirectory.delete(recursive: true);
        }
      }
      rethrow;
    }
  }

  Future<void> _waitForFirstSegment() async {
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    while (DateTime.now().isBefore(deadline)) {
      if (_failure != null) throw StateError(_failure!);
      await _refreshSegments();
      if (_segments.isNotEmpty) return;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    throw TimeoutException(
      'DVB timeshift did not receive a complete transport-stream segment.'
      '${_lastProcessError.isEmpty ? '' : ' $_lastProcessError'}',
    );
  }

  String get _lastProcessError {
    final errors = [
      _zapError.trim(),
      _ffmpegError.trim(),
    ].where((value) => value.isNotEmpty).toList();
    return errors.isEmpty ? '' : errors.join(' ');
  }

  void _forwardTransportStream(List<int> bytes) {
    if (_stopped || bytes.isEmpty) return;
    try {
      _ffmpegProcess.stdin.add(bytes);
      final events = _eitParser.add(bytes);
      if (events.isNotEmpty) {
        _epgController.add(_eitParser.eventsForService(serviceId));
      }
    } catch (error) {
      _handleFailure(error);
    }
  }

  void _onZapOutputClosed() {
    if (_stopped) return;
    unawaited(
      _ffmpegProcess.stdin.close().catchError((Object error) {
        _handleFailure(error);
      }),
    );
  }

  Future<void> _watchProcessExit(Process process, String name) async {
    final exitCode = await process.exitCode;
    if (!_stopped) {
      _handleFailure(
        '$name exited with status $exitCode.'
        '${_lastProcessError.isEmpty ? '' : ' $_lastProcessError'}',
      );
    }
  }

  void _appendZapError(String value) {
    _zapError = _boundedError('$_zapError$value');
  }

  void _appendFfmpegError(String value) {
    _ffmpegError = _boundedError('$_ffmpegError$value');
  }

  String _boundedError(String value) =>
      value.length <= 4096 ? value : value.substring(value.length - 4096);

  void _handleFailure(Object error) {
    if (_stopped || _failure != null) return;
    _failure = error.toString();
    if (!_epgController.isClosed) _epgController.addError(error);
    unawaited(
      stop().catchError((Object stopError) {
        stderr.writeln('Could not stop failed DVB timeshift: $stopError');
      }),
    );
  }

  Future<void> _refreshSegments() async {
    if (_stopped || _refreshingSegments) return;
    _refreshingSegments = true;
    try {
      final manifest = File(_segmentManifestPath);
      if (!await manifest.exists()) return;
      final csv = await manifest.readAsString();
      final segments = <_DvbSegment>[];
      for (final line in const LineSplitter().convert(csv)) {
        final columns = line.split(',');
        if (columns.length < 3) continue;
        final name = p.basename(columns[0].replaceAll('"', '').trim());
        if (!RegExp(r'^segment-\d{8}\.ts$').hasMatch(name)) continue;
        final start = double.tryParse(columns[1].trim());
        final end = double.tryParse(columns[2].trim());
        final file = File(p.join(_workingDirectory.path, name));
        if (start == null ||
            end == null ||
            !start.isFinite ||
            !end.isFinite ||
            end <= start ||
            !await file.exists()) {
          continue;
        }
        final sequence = int.parse(
          RegExp(r'(\d{8})\.ts$').firstMatch(name)!.group(1)!,
        );
        segments.add(
          _DvbSegment(
            name: name,
            sequence: sequence,
            startSeconds: start,
            endSeconds: end,
            size: await file.length(),
          ),
        );
      }
      segments.sort((left, right) => left.sequence.compareTo(right.sequence));
      await _enforceBufferLimits(segments);
      _segments
        ..clear()
        ..addAll(segments);
    } catch (error) {
      _handleFailure('Could not maintain the DVB timeshift buffer: $error');
    } finally {
      _refreshingSegments = false;
    }
  }

  Future<void> _enforceBufferLimits(List<_DvbSegment> segments) async {
    var totalBytes = 0;
    await for (final entity in _workingDirectory.list(followLinks: false)) {
      if (entity is! File ||
          !RegExp(r'^segment-\d{8}\.ts$').hasMatch(p.basename(entity.path))) {
        continue;
      }
      totalBytes += await entity.length();
    }
    while (segments.isNotEmpty) {
      final bufferedSeconds =
          segments.last.endSeconds - segments.first.startSeconds;
      if (totalBytes <= maxBufferBytes &&
          bufferedSeconds <= maxBufferDuration.inSeconds) {
        return;
      }
      final oldest = segments.removeAt(0);
      final file = File(p.join(_workingDirectory.path, oldest.name));
      if (await file.exists()) await file.delete();
      totalBytes -= oldest.size;
    }
    if (totalBytes > maxBufferBytes) {
      throw StateError(
        'The active DVB segment exceeded the 2 GiB timeshift limit.',
      );
    }
  }

  String _makePlaylist() {
    if (_segments.isEmpty) {
      return '#EXTM3U\n#EXT-X-VERSION:3\n#EXT-X-TARGETDURATION:4\n'
          '#EXT-X-MEDIA-SEQUENCE:0\n';
    }
    final targetDuration = _segments
        .map((segment) => segment.durationSeconds.ceil())
        .reduce((left, right) => left > right ? left : right);
    final buffer = StringBuffer()
      ..writeln('#EXTM3U')
      ..writeln('#EXT-X-VERSION:3')
      ..writeln('#EXT-X-TARGETDURATION:$targetDuration')
      ..writeln('#EXT-X-MEDIA-SEQUENCE:${_segments.first.sequence}');
    for (final segment in _segments) {
      buffer
        ..writeln('#EXTINF:${segment.durationSeconds.toStringAsFixed(3)},')
        ..writeln('/segments/${Uri.encodeComponent(segment.name)}');
    }
    return buffer.toString();
  }

  Future<void> _serveRequest(HttpRequest request) async {
    if (request.method != 'GET' && request.method != 'HEAD') {
      request.response
        ..statusCode = HttpStatus.methodNotAllowed
        ..headers.set(HttpHeaders.allowHeader, 'GET, HEAD');
      await request.response.close();
      return;
    }
    if (request.uri.path == '/playlist.m3u8') {
      request.response
        ..headers.contentType = ContentType('application', 'vnd.apple.mpegurl')
        ..headers.set(HttpHeaders.cacheControlHeader, 'no-cache, no-store')
        ..write(_makePlaylist());
      await request.response.close();
      return;
    }
    if (request.uri.pathSegments.length == 2 &&
        request.uri.pathSegments.first == 'segments') {
      final name = request.uri.pathSegments[1];
      final segment = _segments.where((item) => item.name == name);
      if (segment.isEmpty) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      final file = File(p.join(_workingDirectory.path, name));
      if (!await file.exists()) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      request.response
        ..headers.contentType = ContentType('video', 'mp2t')
        ..headers.set(HttpHeaders.cacheControlHeader, 'no-store')
        ..contentLength = await file.length();
      if (request.method == 'GET') {
        await request.response.addStream(file.openRead());
      }
      await request.response.close();
      return;
    }
    request.response.statusCode = HttpStatus.notFound;
    await request.response.close();
  }

  Future<void> stop() => _stopFuture ??= _stop();

  Future<void> _stop() async {
    if (_stopped) return;
    _stopped = true;
    _maintenanceTimer.cancel();
    await _zapStdoutSubscription.cancel();
    await _zapStderrSubscription.cancel();
    await _ffmpegStderrSubscription.cancel();
    await _httpSubscription.cancel();
    await _server.close(force: true);
    await Future.wait([
      _terminateDvbProcess(_zapProcess),
      _terminateDvbProcess(_ffmpegProcess),
    ]);
    if (!_epgController.isClosed) await _epgController.close();
    if (await _workingDirectory.exists()) {
      await _workingDirectory.delete(recursive: true);
    }
  }
}

class LinuxDvbTimeshiftManager {
  LinuxDvbTimeshiftManager._();

  static LinuxDvbTimeshiftSession? active;

  static Future<LinuxDvbTimeshiftSession> start({
    required int adapter,
    required int frontend,
    required String channelsFile,
    required String channel,
    required int serviceId,
  }) async {
    await stop();
    final session = await LinuxDvbTimeshiftSession.start(
      adapter: adapter,
      frontend: frontend,
      channelsFile: channelsFile,
      channel: channel,
      serviceId: serviceId,
    );
    active = session;
    return session;
  }

  static Future<void> stop() async {
    final session = active;
    active = null;
    if (session != null) await session.stop();
  }
}
