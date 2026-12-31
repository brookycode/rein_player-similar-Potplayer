enum AspectRatioMode {
  keepAspectRatio,
  stretchKeepingAspectRatio,
  stretch,
  halfOutputSize,
  outputSize,
  oneAndHalfOutputSize,
  doubleOutputSize,
}

extension AspectRatioModePresentation on AspectRatioMode {
  bool get stretchesToOutput => this == AspectRatioMode.stretch;

  bool get fillsOutputPreservingAspect =>
      this == AspectRatioMode.stretchKeepingAspectRatio;

  double get outputScale => switch (this) {
        AspectRatioMode.halfOutputSize => 0.5,
        AspectRatioMode.oneAndHalfOutputSize => 1.5,
        AspectRatioMode.doubleOutputSize => 2,
        _ => 1,
      };
}

enum AspectRatioOverride {
  display,
  original,
  ratio4x3,
  ratio16x9,
  ratio16x10,
  ratio185x100,
  ratio235x100,
  square,
  custom,
}

class AspectRatioConfiguration {
  const AspectRatioConfiguration({
    this.mode = AspectRatioMode.keepAspectRatio,
    this.aspectRatioOverride = AspectRatioOverride.original,
    this.customWidth = 4,
    this.customHeight = 3,
  });

  static const schemaVersion = 1;
  static const minCustomRatioDimension = 1;
  static const maxCustomRatioDimension = 10000;
  static const defaultValue = AspectRatioConfiguration();

  final AspectRatioMode mode;
  final AspectRatioOverride aspectRatioOverride;
  final int customWidth;
  final int customHeight;

  double? aspectRatio({required double displayAspectRatio}) =>
      switch (aspectRatioOverride) {
        AspectRatioOverride.display => displayAspectRatio,
        AspectRatioOverride.original => null,
        AspectRatioOverride.ratio4x3 => 4 / 3,
        AspectRatioOverride.ratio16x9 => 16 / 9,
        AspectRatioOverride.ratio16x10 => 16 / 10,
        AspectRatioOverride.ratio185x100 => 1.85,
        AspectRatioOverride.ratio235x100 => 2.35,
        AspectRatioOverride.square => 1,
        AspectRatioOverride.custom => customWidth / customHeight,
      };

  AspectRatioMode effectiveMode({
    required bool fullscreenKeepAspectRatio,
    required bool fullscreenStretch,
  }) {
    if (fullscreenStretch) return AspectRatioMode.stretch;
    if (fullscreenKeepAspectRatio) return AspectRatioMode.keepAspectRatio;
    return mode;
  }

  AspectRatioConfiguration copyWith({
    AspectRatioMode? mode,
    AspectRatioOverride? aspectRatioOverride,
    int? customWidth,
    int? customHeight,
  }) =>
      AspectRatioConfiguration(
        mode: mode ?? this.mode,
        aspectRatioOverride: aspectRatioOverride ?? this.aspectRatioOverride,
        customWidth: customWidth ?? this.customWidth,
        customHeight: customHeight ?? this.customHeight,
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'mode': mode.name,
        'override': aspectRatioOverride.name,
        'customWidth': customWidth,
        'customHeight': customHeight,
      };

  static AspectRatioConfiguration fromJson(Object? value) {
    if (value is! Map || value['schemaVersion'] != schemaVersion) {
      return defaultValue;
    }
    return AspectRatioConfiguration(
      mode:
          _enumValue(AspectRatioMode.values, value['mode'], defaultValue.mode),
      aspectRatioOverride: _enumValue(
        AspectRatioOverride.values,
        value['override'],
        defaultValue.aspectRatioOverride,
      ),
      customWidth: _boundedInteger(
        value['customWidth'],
        defaultValue.customWidth,
      ),
      customHeight: _boundedInteger(
        value['customHeight'],
        defaultValue.customHeight,
      ),
    );
  }

  static T _enumValue<T extends Enum>(List<T> values, Object? raw, T fallback) {
    for (final item in values) {
      if (item.name == raw) return item;
    }
    return fallback;
  }

  static int _boundedInteger(Object? raw, int fallback) => raw is int &&
          raw >= minCustomRatioDimension &&
          raw <= maxCustomRatioDimension
      ? raw
      : fallback;

  @override
  bool operator ==(Object other) =>
      other is AspectRatioConfiguration &&
      other.mode == mode &&
      other.aspectRatioOverride == aspectRatioOverride &&
      other.customWidth == customWidth &&
      other.customHeight == customHeight;

  @override
  int get hashCode =>
      Object.hash(mode, aspectRatioOverride, customWidth, customHeight);
}
