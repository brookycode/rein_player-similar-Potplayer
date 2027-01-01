class WindowSizeConfiguration {
  const WindowSizeConfiguration({
    this.desktopSizePercentages = defaultDesktopSizePercentages,
  });

  static const schemaVersion = 1;
  static const minDesktopSizePercent = 10;
  static const maxDesktopSizePercent = 100;
  static const defaultDesktopSizePercentages = [30, 45, 60, 75];
  static const defaultValue = WindowSizeConfiguration();

  final List<int> desktopSizePercentages;

  WindowSizeConfiguration copyWith({
    List<int>? desktopSizePercentages,
  }) =>
      WindowSizeConfiguration(
        desktopSizePercentages:
            desktopSizePercentages ?? this.desktopSizePercentages,
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'desktopSizePercentages': desktopSizePercentages,
      };

  static WindowSizeConfiguration fromJson(Object? value) {
    if (value is! Map || value['schemaVersion'] != schemaVersion) {
      return defaultValue;
    }
    final values = value['desktopSizePercentages'];
    if (values is! List ||
        values.length != defaultDesktopSizePercentages.length) {
      return defaultValue;
    }
    final percentages = <int>[];
    for (final raw in values) {
      if (raw is! int ||
          raw < minDesktopSizePercent ||
          raw > maxDesktopSizePercent) {
        return defaultValue;
      }
      percentages.add(raw);
    }
    return WindowSizeConfiguration(
      desktopSizePercentages: List.unmodifiable(percentages),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WindowSizeConfiguration &&
      _listEquals(other.desktopSizePercentages, desktopSizePercentages);

  @override
  int get hashCode => Object.hashAll(desktopSizePercentages);
}

bool _listEquals(List<int> first, List<int> second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}
