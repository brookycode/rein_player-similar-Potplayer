import 'package:material_ui/material_ui.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/constants/subtitle_constants.dart';

/// Model for subtitle customization settings
class SubtitleSettings {
  /// Font family for subtitles
  String fontFamily;

  /// Font size in points
  double fontSize;

  /// Whether subtitle text is bold
  bool isBold;

  /// Whether subtitle text is italic
  bool isItalic;

  /// Whether subtitle text is underlined
  bool isUnderlined;

  /// Whether subtitle text is struck through
  bool isStrikethrough;

  /// Additional spacing between characters, in logical pixels
  double letterSpacing;

  /// Vertical position offset (negative = up, positive = down)
  double verticalPosition;

  /// Horizontal position offset (negative = left, positive = right)
  double horizontalPosition;

  /// Text color
  Color textColor;

  /// Background color
  Color backgroundColor;

  /// Text outline color
  Color outlineColor;

  /// Outline width
  double outlineWidth;

  /// Text alignment
  TextAlign textAlign;

  SubtitleSettings({
    this.fontFamily = 'Segoe UI',
    this.fontSize = 20.0,
    this.isBold = false,
    this.isItalic = false,
    this.isUnderlined = false,
    this.isStrikethrough = false,
    this.letterSpacing = 0.0,
    this.verticalPosition = 0.0,
    this.horizontalPosition = 0.0,
    this.textColor = Colors.white,
    this.backgroundColor = const Color(0x99000000),
    this.outlineColor = Colors.black,
    this.outlineWidth = 1.5,
    this.textAlign = TextAlign.center,
  });

  /// Create from JSON
  factory SubtitleSettings.fromJson(Map<String, dynamic> json) {
    return SubtitleSettings(
      fontFamily:
          json[RpKeysConstants.subtitleFontFamilyKey] as String? ?? 'Segoe UI',
      fontSize:
          (json[RpKeysConstants.subtitleFontSizeKey] as num?)?.toDouble() ??
          20.0,
      isBold: json[RpKeysConstants.subtitleBoldKey] as bool? ?? false,
      isItalic: json[RpKeysConstants.subtitleItalicKey] as bool? ?? false,
      isUnderlined:
          json[RpKeysConstants.subtitleUnderlineKey] as bool? ?? false,
      isStrikethrough:
          json[RpKeysConstants.subtitleStrikethroughKey] as bool? ?? false,
      letterSpacing:
          ((json[RpKeysConstants.subtitleLetterSpacingKey] as num?)
                      ?.toDouble() ??
                  0.0)
              .clamp(
                SubtitleConstants.minLetterSpacing,
                SubtitleConstants.maxLetterSpacing,
              )
              .toDouble(),
      verticalPosition:
          (json[RpKeysConstants.subtitleVerticalPositionKey] as num?)
              ?.toDouble() ??
          0.0,
      horizontalPosition:
          (json[RpKeysConstants.subtitleHorizontalPositionKey] as num?)
              ?.toDouble() ??
          0.0,
      textColor: Color(
        json[RpKeysConstants.subtitleTextColorKey] as int? ??
            RpColors.white.toARGB32(),
      ),
      backgroundColor: Color(
        json[RpKeysConstants.subtitleBackgroundColorKey] as int? ?? 0x99000000,
      ),
      outlineColor: Color(
        json[RpKeysConstants.subtitleOutlineColorKey] as int? ?? 0xFF000000,
      ),
      outlineWidth:
          (json[RpKeysConstants.subtitleOutlineWidthKey] as num?)?.toDouble() ??
          1.5,
      textAlign: TextAlign
          .values[json[RpKeysConstants.subtitleTextAlignKey] as int? ?? 1],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      RpKeysConstants.subtitleFontFamilyKey: fontFamily,
      RpKeysConstants.subtitleFontSizeKey: fontSize,
      RpKeysConstants.subtitleBoldKey: isBold,
      RpKeysConstants.subtitleItalicKey: isItalic,
      RpKeysConstants.subtitleUnderlineKey: isUnderlined,
      RpKeysConstants.subtitleStrikethroughKey: isStrikethrough,
      RpKeysConstants.subtitleLetterSpacingKey: letterSpacing,
      RpKeysConstants.subtitleVerticalPositionKey: verticalPosition,
      RpKeysConstants.subtitleHorizontalPositionKey: horizontalPosition,
      RpKeysConstants.subtitleTextColorKey: textColor.toARGB32(),
      RpKeysConstants.subtitleBackgroundColorKey: backgroundColor.toARGB32(),
      RpKeysConstants.subtitleOutlineColorKey: outlineColor.toARGB32(),
      RpKeysConstants.subtitleOutlineWidthKey: outlineWidth,
      RpKeysConstants.subtitleTextAlignKey: textAlign.index,
    };
  }

  /// Create a copy with modifications
  SubtitleSettings copyWith({
    String? fontFamily,
    double? fontSize,
    bool? isBold,
    bool? isItalic,
    bool? isUnderlined,
    bool? isStrikethrough,
    double? letterSpacing,
    double? verticalPosition,
    double? horizontalPosition,
    Color? textColor,
    Color? backgroundColor,
    Color? outlineColor,
    double? outlineWidth,
    TextAlign? textAlign,
  }) {
    return SubtitleSettings(
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      isBold: isBold ?? this.isBold,
      isItalic: isItalic ?? this.isItalic,
      isUnderlined: isUnderlined ?? this.isUnderlined,
      isStrikethrough: isStrikethrough ?? this.isStrikethrough,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      verticalPosition: verticalPosition ?? this.verticalPosition,
      horizontalPosition: horizontalPosition ?? this.horizontalPosition,
      textColor: textColor ?? this.textColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      outlineColor: outlineColor ?? this.outlineColor,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      textAlign: textAlign ?? this.textAlign,
    );
  }

  /// Reset to defaults
  static SubtitleSettings defaults() {
    return SubtitleSettings();
  }

  TextStyle toTextStyle() {
    final decorations = <TextDecoration>[
      if (isUnderlined) TextDecoration.underline,
      if (isStrikethrough) TextDecoration.lineThrough,
    ];
    final decoration = decorations.isEmpty
        ? TextDecoration.none
        : TextDecoration.combine(decorations);

    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
      decoration: decoration,
      letterSpacing: letterSpacing,
      color: textColor,
      backgroundColor: backgroundColor,
      shadows: [
        Shadow(
          offset: Offset(outlineWidth, outlineWidth),
          color: outlineColor,
          blurRadius: outlineWidth,
        ),
        Shadow(
          offset: Offset(-outlineWidth, -outlineWidth),
          color: outlineColor,
          blurRadius: outlineWidth,
        ),
        Shadow(
          offset: Offset(outlineWidth, -outlineWidth),
          color: outlineColor,
          blurRadius: outlineWidth,
        ),
        Shadow(
          offset: Offset(-outlineWidth, outlineWidth),
          color: outlineColor,
          blurRadius: outlineWidth,
        ),
      ],
    );
  }
}
