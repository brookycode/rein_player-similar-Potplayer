class FrameSizeTransform {
  const FrameSizeTransform({
    this.scaleX = 1,
    this.scaleY = 1,
    this.positionX = 0,
    this.positionY = 0,
  });

  static const minScale = 0.5;
  static const maxScale = 3.0;
  static const minPosition = -1.0;
  static const maxPosition = 1.0;
  static const defaultValue = FrameSizeTransform();

  final double scaleX;
  final double scaleY;
  final double positionX;
  final double positionY;

  FrameSizeTransform copyWith({
    double? scaleX,
    double? scaleY,
    double? positionX,
    double? positionY,
  }) =>
      FrameSizeTransform(
        scaleX: scaleX ?? this.scaleX,
        scaleY: scaleY ?? this.scaleY,
        positionX: positionX ?? this.positionX,
        positionY: positionY ?? this.positionY,
      );

  Map<String, double> toJson() => {
        'scaleX': scaleX,
        'scaleY': scaleY,
        'positionX': positionX,
        'positionY': positionY,
      };

  static FrameSizeTransform? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final scaleX = _validNumber(value['scaleX'], minScale, maxScale);
    final scaleY = _validNumber(value['scaleY'], minScale, maxScale);
    final positionX =
        _validNumber(value['positionX'], minPosition, maxPosition);
    final positionY =
        _validNumber(value['positionY'], minPosition, maxPosition);
    if (scaleX == null ||
        scaleY == null ||
        positionX == null ||
        positionY == null) {
      return null;
    }
    return FrameSizeTransform(
      scaleX: scaleX,
      scaleY: scaleY,
      positionX: positionX,
      positionY: positionY,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FrameSizeTransform &&
      other.scaleX == scaleX &&
      other.scaleY == scaleY &&
      other.positionX == positionX &&
      other.positionY == positionY;

  @override
  int get hashCode => Object.hash(scaleX, scaleY, positionX, positionY);
}

class FrameSizeMargins {
  const FrameSizeMargins({
    this.top = 0,
    this.left = 0,
    this.right = 0,
    this.bottom = 0,
  });

  static const maxMarginPercent = 30.0;
  static const defaultValue = FrameSizeMargins();

  final double top;
  final double left;
  final double right;
  final double bottom;

  FrameSizeMargins copyWith({
    double? top,
    double? left,
    double? right,
    double? bottom,
  }) =>
      FrameSizeMargins(
        top: top ?? this.top,
        left: left ?? this.left,
        right: right ?? this.right,
        bottom: bottom ?? this.bottom,
      );

  Map<String, double> toJson() => {
        'top': top,
        'left': left,
        'right': right,
        'bottom': bottom,
      };

  static FrameSizeMargins? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final top = _validNumber(value['top'], 0, maxMarginPercent);
    final left = _validNumber(value['left'], 0, maxMarginPercent);
    final right = _validNumber(value['right'], 0, maxMarginPercent);
    final bottom = _validNumber(value['bottom'], 0, maxMarginPercent);
    if (top == null || left == null || right == null || bottom == null) {
      return null;
    }
    return FrameSizeMargins(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FrameSizeMargins &&
      other.top == top &&
      other.left == left &&
      other.right == right &&
      other.bottom == bottom;

  @override
  int get hashCode => Object.hash(top, left, right, bottom);
}

class FrameSizePreset {
  const FrameSizePreset({
    required this.id,
    required this.name,
    required this.transform,
  });

  static const defaultId = 'builtin:default';
  static const builtIns = <FrameSizePreset>[
    FrameSizePreset(
      id: defaultId,
      name: 'Default',
      transform: FrameSizeTransform.defaultValue,
    ),
    FrameSizePreset(
      id: 'builtin:zoom-1',
      name: 'Zoom 1',
      transform: FrameSizeTransform(scaleX: 1.25, scaleY: 1.25),
    ),
    FrameSizePreset(
      id: 'builtin:zoom-2',
      name: 'Zoom 2',
      transform: FrameSizeTransform(scaleX: 1.5, scaleY: 1.5),
    ),
    FrameSizePreset(
      id: 'builtin:zoom-3',
      name: 'Zoom 3',
      transform: FrameSizeTransform(scaleX: 2, scaleY: 2),
    ),
    FrameSizePreset(
      id: 'builtin:width-1',
      name: 'Increasing width 1',
      transform: FrameSizeTransform(scaleX: 1.2),
    ),
    FrameSizePreset(
      id: 'builtin:width-2',
      name: 'Increasing width 2',
      transform: FrameSizeTransform(scaleX: 1.4),
    ),
    FrameSizePreset(
      id: 'builtin:width-3',
      name: 'Increasing width 3',
      transform: FrameSizeTransform(scaleX: 1.6),
    ),
    FrameSizePreset(
      id: 'builtin:height-1',
      name: 'Increasing height 1',
      transform: FrameSizeTransform(scaleY: 1.2),
    ),
    FrameSizePreset(
      id: 'builtin:height-2',
      name: 'Increasing height 2',
      transform: FrameSizeTransform(scaleY: 1.4),
    ),
    FrameSizePreset(
      id: 'builtin:height-3',
      name: 'Increasing height 3',
      transform: FrameSizeTransform(scaleY: 1.6),
    ),
  ];

  static const maxNameLength = 64;

  final String id;
  final String name;
  final FrameSizeTransform transform;

  bool get isBuiltIn => id.startsWith('builtin:');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'transform': transform.toJson(),
      };

  static FrameSizePreset? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final name = value['name'];
    if (id is! String ||
        id.isEmpty ||
        id.length > 100 ||
        id.startsWith('builtin:') ||
        name is! String ||
        name.trim().isEmpty ||
        name.trim().length > maxNameLength ||
        name.contains(RegExp(r'[\r\n]'))) {
      return null;
    }
    final transform = FrameSizeTransform.tryFromJson(value['transform']);
    if (transform == null) return null;
    return FrameSizePreset(
      id: id,
      name: name.trim(),
      transform: transform,
    );
  }
}

class FrameSizeConfiguration {
  const FrameSizeConfiguration({
    this.transform = FrameSizeTransform.defaultValue,
    this.margins = FrameSizeMargins.defaultValue,
    this.marginsOnlyInFullscreen = false,
    this.rememberSizePosition = false,
    this.rememberMargins = false,
    this.customPresets = const [],
  });

  static const schemaVersion = 1;
  static const maxPresets = 50;
  static const defaultValue = FrameSizeConfiguration();

  final FrameSizeTransform transform;
  final FrameSizeMargins margins;
  final bool marginsOnlyInFullscreen;
  final bool rememberSizePosition;
  final bool rememberMargins;
  final List<FrameSizePreset> customPresets;

  FrameSizeConfiguration copyWith({
    FrameSizeTransform? transform,
    FrameSizeMargins? margins,
    bool? marginsOnlyInFullscreen,
    bool? rememberSizePosition,
    bool? rememberMargins,
    List<FrameSizePreset>? customPresets,
  }) =>
      FrameSizeConfiguration(
        transform: transform ?? this.transform,
        margins: margins ?? this.margins,
        marginsOnlyInFullscreen:
            marginsOnlyInFullscreen ?? this.marginsOnlyInFullscreen,
        rememberSizePosition: rememberSizePosition ?? this.rememberSizePosition,
        rememberMargins: rememberMargins ?? this.rememberMargins,
        customPresets: customPresets ?? this.customPresets,
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'transform': transform.toJson(),
        'margins': margins.toJson(),
        'marginsOnlyInFullscreen': marginsOnlyInFullscreen,
        'rememberSizePosition': rememberSizePosition,
        'rememberMargins': rememberMargins,
        'customPresets':
            customPresets.map((preset) => preset.toJson()).toList(),
      };

  static FrameSizeConfiguration fromJson(Object? value) {
    if (value is! Map || value['schemaVersion'] != schemaVersion) {
      return defaultValue;
    }
    final transform = FrameSizeTransform.tryFromJson(value['transform']) ??
        defaultValue.transform;
    final margins =
        FrameSizeMargins.tryFromJson(value['margins']) ?? defaultValue.margins;
    final rawPresets = value['customPresets'];
    final presets = <FrameSizePreset>[];
    if (rawPresets is List && rawPresets.length <= maxPresets) {
      for (final entry in rawPresets) {
        final preset = FrameSizePreset.tryFromJson(entry);
        if (preset == null ||
            presets.any((existing) =>
                existing.id == preset.id ||
                existing.name.toLowerCase() == preset.name.toLowerCase())) {
          continue;
        }
        presets.add(preset);
      }
    }
    return FrameSizeConfiguration(
      transform: transform,
      margins: margins,
      marginsOnlyInFullscreen: value['marginsOnlyInFullscreen'] is bool
          ? value['marginsOnlyInFullscreen'] as bool
          : false,
      rememberSizePosition: value['rememberSizePosition'] is bool
          ? value['rememberSizePosition'] as bool
          : false,
      rememberMargins: value['rememberMargins'] is bool
          ? value['rememberMargins'] as bool
          : false,
      customPresets: presets,
    );
  }
}

double? _validNumber(Object? value, double minimum, double maximum) {
  if (value is! num || !value.isFinite || value < minimum || value > maximum) {
    return null;
  }
  return value.toDouble();
}
