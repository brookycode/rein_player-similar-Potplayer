import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jovial_svg/jovial_svg.dart';

class RpSvgAsset extends StatelessWidget {
  const RpSvgAsset(
    this.assetPath, {
    super.key,
    this.color,
  });

  final String assetPath;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ScalableImageWidget.fromSISource(
      si: ScalableImageSource.fromSvg(
        rootBundle,
        assetPath,
        currentColor: color,
      ),
      fit: BoxFit.contain,
    );
  }
}
