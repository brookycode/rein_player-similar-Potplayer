import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LinuxDiscNavigationDialog extends StatelessWidget {
  const LinuxDiscNavigationDialog({super.key});

  Future<void> _send(String action) async {
    try {
      await ControlsController.to.navigateMpvDisc(action);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.linuxDiscNavigationFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Widget _commandButton(String label, String action) =>
      TextButton(onPressed: () => _send(action), child: Text(label));

  Widget _directionButton({
    required String label,
    required IconData icon,
    required String action,
  }) => IconButton(
    tooltip: label,
    color: RpColors.white,
    onPressed: () => _send(action),
    icon: Icon(icon),
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: RpColors.gray_900,
    title: Text(
      LocaleKeys.linuxDiscNavigation.tr,
      style: const TextStyle(color: RpColors.white),
    ),
    content: SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              _commandButton(LocaleKeys.linuxDiscNavigationMenu.tr, 'menu'),
              _commandButton(
                LocaleKeys.linuxDiscNavigationTitleMenu.tr,
                'title-menu',
              ),
              _commandButton(LocaleKeys.linuxDiscNavigationPopup.tr, 'popup'),
              _commandButton(LocaleKeys.linuxDiscNavigationPrevious.tr, 'prev'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 48),
              _directionButton(
                label: LocaleKeys.linuxDiscNavigationUp.tr,
                icon: Icons.keyboard_arrow_up,
                action: 'up',
              ),
              const SizedBox(width: 48),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _directionButton(
                label: LocaleKeys.linuxDiscNavigationLeft.tr,
                icon: Icons.keyboard_arrow_left,
                action: 'left',
              ),
              _commandButton(LocaleKeys.linuxDiscNavigationSelect.tr, 'select'),
              _directionButton(
                label: LocaleKeys.linuxDiscNavigationRight.tr,
                icon: Icons.keyboard_arrow_right,
                action: 'right',
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 48),
              _directionButton(
                label: LocaleKeys.linuxDiscNavigationDown.tr,
                icon: Icons.keyboard_arrow_down,
                action: 'down',
              ),
              const SizedBox(width: 48),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(LocaleKeys.close.tr),
      ),
    ],
  );
}
