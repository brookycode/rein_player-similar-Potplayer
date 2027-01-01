import 'dart:io';

import 'package:rein_player/core/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/linux_dvb.dart';
import 'package:rein_player/utils/helpers/linux_dvb_timeshift.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LinuxDvbDialog {
  LinuxDvbDialog._();

  static Future<void> show(BuildContext context) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    late final List<LinuxDvbFrontend> frontends;
    late final List<LinuxDvbScanTable> tables;
    late final List<LinuxDvbScanResult> savedScans;
    try {
      frontends = await LinuxDvbFrontend.list();
      tables = await LinuxDvbScanTable.list();
      savedScans = await LinuxDvbScanner.listSavedScans();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.linuxDvbScanFailed.trParams({
          'error': error.toString(),
        }),
      );
      return;
    }
    if (!context.mounted) return;

    LinuxDvbFrontend? selectedFrontend = frontends.isEmpty
        ? null
        : frontends.first;
    LinuxDvbScanTable? selectedTable;
    String? customTablePath;
    var scanResults = savedScans;
    LinuxDvbScanResult? scanResult = scanResults.isEmpty
        ? null
        : scanResults.first;
    String? selectedChannel = scanResult?.channels.isEmpty == true
        ? null
        : scanResult?.channels.first;
    var scanning = false;
    var opening = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            LocaleKeys.menuOpenDigitalTv.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 520,
            height: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    LocaleKeys.linuxDvbScanHint.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 12),
                  if (frontends.isEmpty)
                    Text(
                      LocaleKeys.linuxNoDvbFrontends.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    )
                  else
                    DropdownButtonFormField<LinuxDvbFrontend>(
                      initialValue: selectedFrontend,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxDvbDevice.tr,
                      ),
                      items: frontends
                          .map(
                            (frontend) => DropdownMenuItem(
                              value: frontend,
                              child: Text(
                                LocaleKeys.linuxDvbFrontend.trParams({
                                  'adapter': frontend.adapter.toString(),
                                  'frontend': frontend.frontend.toString(),
                                  'driver': frontend.driver,
                                  'path': frontend.path,
                                }),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: scanning
                          ? null
                          : (frontend) =>
                                setState(() => selectedFrontend = frontend),
                    ),
                  if (tables.isNotEmpty)
                    DropdownButtonFormField<LinuxDvbScanTable>(
                      initialValue: selectedTable,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxSelectDvbScanTable.tr,
                      ),
                      items: tables
                          .map(
                            (table) => DropdownMenuItem(
                              value: table,
                              child: Text(
                                table.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: scanning
                          ? null
                          : (table) => setState(() {
                              selectedTable = table;
                              customTablePath = null;
                            }),
                    ),
                  if (tables.isEmpty && customTablePath == null)
                    Text(
                      LocaleKeys.linuxNoDvbScanTables.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: scanning
                          ? null
                          : () async {
                              final selection = await FilePicker.pickFiles(
                                type: FileType.any,
                              );
                              final selectedFiles = selection;
                              if (selectedFiles.isEmpty) return;
                              final filePath = selectedFiles.single.path;
                              if (filePath != null) {
                                setState(() {
                                  customTablePath = filePath;
                                  selectedTable = null;
                                });
                              }
                            },
                      icon: const Icon(Icons.folder_open),
                      label: Text(LocaleKeys.linuxChooseDvbScanTable.tr),
                    ),
                  ),
                  if (customTablePath != null)
                    Text(
                      customTablePath!,
                      style: const TextStyle(color: RpColors.white_300),
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 12),
                  if (scanning) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(
                      LocaleKeys.linuxDvbScanning.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ],
                  if (scanResults.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: scanResult?.configurationPath,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxDvbSavedScans.tr,
                      ),
                      items: scanResults
                          .map(
                            (result) => DropdownMenuItem(
                              value: result.configurationPath,
                              child: Text(
                                result.label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: scanning
                          ? null
                          : (configurationPath) {
                              if (configurationPath == null) return;
                              final selected = scanResults.firstWhere(
                                (result) =>
                                    result.configurationPath ==
                                    configurationPath,
                              );
                              setState(() {
                                scanResult = selected;
                                selectedChannel = selected.channels.first;
                              });
                            },
                    ),
                  if (scanResult != null) ...[
                    DropdownButtonFormField<String>(
                      initialValue: selectedChannel,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.linuxDvbChannels.tr,
                      ),
                      items: scanResult!.channels
                          .map(
                            (channel) => DropdownMenuItem(
                              value: channel,
                              child: Text(channel),
                            ),
                          )
                          .toList(),
                      onChanged: (channel) =>
                          setState(() => selectedChannel = channel),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${scanResult!.channels.length} '
                      '${LocaleKeys.linuxDvbChannels.tr.toLowerCase()}',
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                    if (selectedChannel != null &&
                        scanResult!.serviceIds[selectedChannel] == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          LocaleKeys.linuxDvbNoServiceId.tr,
                          style: const TextStyle(color: RpColors.white_300),
                        ),
                      ),
                    if (LinuxDvbTimeshiftManager.active != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => _showProgramGuide(context),
                          icon: const Icon(Icons.event_note),
                          label: Text(LocaleKeys.linuxDvbProgramGuide.tr),
                        ),
                      ),
                  ],
                  if (opening) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(
                      LocaleKeys.linuxDvbTimeshiftStarting.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: scanning || opening
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.cancel.tr),
            ),
            TextButton(
              onPressed:
                  scanning ||
                      opening ||
                      selectedFrontend == null ||
                      (customTablePath == null && selectedTable == null)
                  ? null
                  : () async {
                      setState(() {
                        scanning = true;
                        scanResult = null;
                        selectedChannel = null;
                      });
                      try {
                        final result = await LinuxDvbScanner.scan(
                          frontend: selectedFrontend!,
                          scanTablePath: customTablePath ?? selectedTable!.path,
                        );
                        if (!dialogContext.mounted) return;
                        setState(() {
                          scanResults = [result, ...scanResults];
                          scanResult = result;
                          selectedChannel = result.channels.first;
                        });
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxDvbScanFailed.trParams({
                            'error': error.toString(),
                          }),
                        );
                      } finally {
                        if (dialogContext.mounted) {
                          setState(() => scanning = false);
                        }
                      }
                    },
              child: Text(LocaleKeys.linuxDvbScan.tr),
            ),
            ElevatedButton(
              onPressed:
                  opening ||
                      scanResult == null ||
                      selectedChannel == null ||
                      scanResult!.serviceIds[selectedChannel] == null ||
                      selectedFrontend == null
                  ? null
                  : () async {
                      setState(() => opening = true);
                      try {
                        await ControlsController.to.openDvbChannel(
                          channel: selectedChannel!,
                          channelsFile: scanResult!.configurationPath,
                          adapter: selectedFrontend!.adapter,
                          frontend: selectedFrontend!.frontend,
                          serviceId: scanResult!.serviceIds[selectedChannel!]!,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } catch (error) {
                        RpSnackbar.error(
                          message: LocaleKeys.linuxDvbTimeshiftFailed.trParams({
                            'error': error.toString(),
                          }),
                        );
                      } finally {
                        if (dialogContext.mounted) {
                          setState(() => opening = false);
                        }
                      }
                    },
              child: Text(LocaleKeys.navigatorOpen.tr),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _showProgramGuide(BuildContext context) async {
    final session = LinuxDvbTimeshiftManager.active;
    if (session == null) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: RpColors.gray_900,
        title: Text(
          '${LocaleKeys.linuxDvbProgramGuide.tr}: ${session.channel}',
          style: const TextStyle(color: RpColors.white),
        ),
        content: SizedBox(
          width: 520,
          height: 420,
          child: StreamBuilder<List<LinuxDvbEpgEvent>>(
            stream: session.epgUpdates,
            initialData: session.epgForService(session.serviceId),
            builder: (context, snapshot) {
              if (snapshot.hasError || session.failure != null) {
                return Center(
                  child: Text(
                    session.failure ?? snapshot.error.toString(),
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                );
              }
              final events = (snapshot.data ?? const [])
                  .where((event) => event.endsAt.isAfter(DateTime.now()))
                  .take(100)
                  .toList();
              if (events.isEmpty) {
                return Center(
                  child: Text(
                    session.isActive
                        ? LocaleKeys.linuxDvbEpgWaiting.tr
                        : LocaleKeys.linuxDvbNoEpgEvents.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                );
              }
              return ListView.builder(
                itemCount: events.length,
                itemBuilder: (context, index) {
                  final event = events[index];
                  final localStart = event.startsAt.toLocal();
                  final localEnd = event.endsAt.toLocal();
                  final time = MaterialLocalizations.of(context)
                      .formatTimeOfDay(TimeOfDay.fromDateTime(localStart));
                  final endTime = MaterialLocalizations.of(context)
                      .formatTimeOfDay(TimeOfDay.fromDateTime(localEnd));
                  final details = <String>[
                    '$time–$endTime',
                    if (event.description.isNotEmpty) event.description,
                    if (event.contentDescriptorCodes.isNotEmpty)
                      '${LocaleKeys.linuxDvbContentCodes.tr}: '
                          '${event.contentDescriptorCodes.map((code) => '0x${code.toRadixString(16).padLeft(2, '0')}').join(', ')}',
                    if (event.parentalRatings.isNotEmpty)
                      '${LocaleKeys.linuxDvbParentalRatings.tr}: '
                          '${event.parentalRatings.join(', ')}',
                  ];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      event.title,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    subtitle: Text(
                      details.join('\n'),
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(LocaleKeys.close.tr),
          ),
        ],
      ),
    );
  }
}
