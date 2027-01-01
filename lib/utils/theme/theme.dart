import 'package:flutter/material.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/theme/custom/text_theme.dart';

class RpAppTheme {
  RpAppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.fromSeed(
      seedColor: RpColors.accent,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF4F4F4),
  );

  static ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      disabledColor: RpColors.gray_800,
      brightness: Brightness.dark,
      textTheme: RpTextTheme.darkTextTheme,
      scaffoldBackgroundColor: RpColors.black);
}
