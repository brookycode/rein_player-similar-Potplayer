import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class SubtitleNavigatorDialog extends StatelessWidget {
  const SubtitleNavigatorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.to.settings;
    final textColor = settings.navigatorTextColor;
    final secondaryTextColor = settings.navigatorSecondaryTextColor;
    return Dialog(
      backgroundColor: Color(settings.navigatorBackgroundColor),
      child: SizedBox(
        width: 520,
        height: 480,
        child: Column(
          children: [
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: const BoxDecoration(
                color: RpColors.gray_800,
                border: Border(bottom: BorderSide(color: RpColors.black_600)),
              ),
              child: Row(
                children: [
                  Text(
                    LocaleKeys.navigatorSubtitles.tr,
                    style: TextStyle(
                      color: Color(textColor),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: Color(secondaryTextColor),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SubtitleNavigatorPanel(
                textColor: textColor,
                secondaryTextColor: secondaryTextColor,
                previewOnHover: settings.navigatorImagePreviewOnHover,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubtitleNavigatorPanel extends StatelessWidget {
  const SubtitleNavigatorPanel({
    required this.textColor,
    required this.secondaryTextColor,
    this.previewOnHover = false,
    super.key,
  });

  final int textColor;
  final int secondaryTextColor;
  final bool previewOnHover;

  @override
  Widget build(BuildContext context) {
    final controller = SubtitleController.to;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: controller.loadSubtitle,
            icon: const Icon(Icons.folder_open),
            label: Text(LocaleKeys.menuLoadSubtitle.tr),
          ),
        ),
        const Divider(height: 1, color: RpColors.black_600),
        Expanded(
          child: Obx(() {
            final tracks = controller.availableSubtitleTracks;
            if (tracks.isEmpty) {
              return Center(
                child: Text(
                  LocaleKeys.navigatorNoSubtitleTracks.tr,
                  style: TextStyle(color: Color(secondaryTextColor)),
                ),
              );
            }
            final selectedId = controller.currentSubtitleTrack.value?.id;
            return ListView.builder(
              itemCount: tracks.length,
              itemBuilder: (context, index) {
                final track = tracks[index];
                final selected = track.id == selectedId;
                final displayName = SubtitleController.subtitleTrackDisplayName(
                  track,
                );
                final tile = ListTile(
                  dense: true,
                  selected: selected,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected
                        ? RpColors.accent
                        : Color(secondaryTextColor),
                  ),
                  title: Text(
                    displayName,
                    style: TextStyle(
                      color: selected
                          ? Color(textColor)
                          : Color(secondaryTextColor),
                    ),
                  ),
                  subtitle: Text(
                    'Track ${track.id}',
                    style: TextStyle(color: Color(secondaryTextColor)),
                  ),
                  onTap: () => controller.selectSubtitleTrack(track),
                );
                return previewOnHover
                    ? Tooltip(
                        waitDuration: const Duration(milliseconds: 500),
                        message: '$displayName\nTrack ${track.id}',
                        child: tile,
                      )
                    : tile;
              },
            );
          }),
        ),
      ],
    );
  }
}
