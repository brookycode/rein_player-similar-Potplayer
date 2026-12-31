import 'dart:io';

class LinuxPowerSourceReader {
  const LinuxPowerSourceReader({
    this.powerSupplyDirectory = '/sys/class/power_supply',
  });

  final String powerSupplyDirectory;

  Future<bool?> readOnAcPower() async {
    if (!Platform.isLinux) return null;
    final directory = Directory(powerSupplyDirectory);
    try {
      if (!await directory.exists()) return null;

      var hasBattery = false;
      var mainsStatusKnown = true;
      await for (final entity in directory.list(followLinks: true)) {
        final type = (await File('${entity.path}/type').readAsString())
            .trim()
            .toLowerCase();
        if (type == 'battery') {
          hasBattery = true;
        } else if (type == 'mains') {
          final online =
              (await File('${entity.path}/online').readAsString()).trim();
          if (online == '1') return true;
          if (online != '0') mainsStatusKnown = false;
        }
      }
      if (!mainsStatusKnown) return null;
      if (hasBattery) return false;
      return null;
    } on FileSystemException {
      return null;
    }
  }
}
