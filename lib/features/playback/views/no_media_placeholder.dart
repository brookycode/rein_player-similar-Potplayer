import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class RpNoMediaPlaceholder extends StatelessWidget {
  const RpNoMediaPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      builder: (controller) {
        final logoPath =
            Platform.isLinux ? controller.settings.playerIdleLogoPath : '';
        if (logoPath.isEmpty) return _defaultLogo();

        final image = FileImage(File(logoPath));
        Widget logoErrorBuilder(
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) =>
            Center(
              child: Text(
                LocaleKeys.menuIdleLogoLoadFailed.tr,
                style: const TextStyle(color: RpColors.gray_800),
              ),
            );
        final position = controller.settings.playerIdleLogoPosition;

        return switch (position) {
          SkinLogoPosition.center => Center(
              child: Image(
                image: ResizeImage(
                  image,
                  width: 1024,
                  height: 1024,
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.none,
                errorBuilder: logoErrorBuilder,
              ),
            ),
          SkinLogoPosition.tile => SizedBox.expand(
              child: Image(
                image: ResizeImage(
                  image,
                  width: 512,
                  height: 512,
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.none,
                repeat: ImageRepeat.repeat,
                errorBuilder: logoErrorBuilder,
              ),
            ),
          SkinLogoPosition.stretch => SizedBox.expand(
              child: Image(
                image: ResizeImage(
                  image,
                  width: 1024,
                  height: 1024,
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.fill,
                errorBuilder: logoErrorBuilder,
              ),
            ),
          SkinLogoPosition.fit => SizedBox.expand(
              child: Image(
                image: ResizeImage(
                  image,
                  width: 1024,
                  height: 1024,
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.contain,
                errorBuilder: logoErrorBuilder,
              ),
            ),
        };
      },
    );
  }

  Widget _defaultLogo() => Center(
        child: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'R',
                style: TextStyle(color: RpColors.accent, fontSize: 50),
              ),
              TextSpan(
                text: 'einPlayer',
                style: TextStyle(fontSize: 25, color: RpColors.gray_800),
              ),
            ],
          ),
        ),
      );
}
