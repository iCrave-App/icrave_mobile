import 'package:flutter/material.dart';

@immutable
class CraveButtonThemeExtension extends ThemeExtension<CraveButtonThemeExtension> {
  const CraveButtonThemeExtension({
    required this.elevatedButtonTextStyle,
    required this.disabledElevatedButtonTextStyle,
    required this.outlineButtonTextStyle,
    required this.disabledOutlinedButtonTextStyle,
    required this.textButtonTextStyle,
    required this.disabledTextButtonTextStyle,
    required this.radioBorderSideColor,
    required this.radioActiveSideColor,
    required this.paginationBgColor,
    required this.paginationTextColor,
  });

  final TextStyle? elevatedButtonTextStyle;
  final TextStyle? disabledElevatedButtonTextStyle;
  final TextStyle? outlineButtonTextStyle;
  final TextStyle? disabledOutlinedButtonTextStyle;
  final TextStyle? textButtonTextStyle;
  final TextStyle? disabledTextButtonTextStyle;
  final Color? radioBorderSideColor;
  final Color? radioActiveSideColor;
  final Color? paginationBgColor;
  final Color? paginationTextColor;

  @override
  CraveButtonThemeExtension copyWith(
      {TextStyle? elevatedButtonTextStyle,
        TextStyle? disabledElevatedButtonTextStyle,
        TextStyle? outlineButtonTextStyle,
        TextStyle? disabledOutlinedButtonTextStyle,
        TextStyle? textButtonTextStyle,
        TextStyle? disabledTextButtonTextStyle,
        Color? radioBorderSideColor,
        Color? radioActiveSideColor,
        Color? paginationBgColor,
        Color? paginationTextColor}) {
    return CraveButtonThemeExtension(
      radioBorderSideColor: radioBorderSideColor ?? this.radioBorderSideColor,
      radioActiveSideColor: radioActiveSideColor ?? this.radioActiveSideColor,
      textButtonTextStyle: textButtonTextStyle ?? this.textButtonTextStyle,
      disabledTextButtonTextStyle:
      disabledTextButtonTextStyle ?? this.disabledTextButtonTextStyle,
      elevatedButtonTextStyle:
      elevatedButtonTextStyle ?? this.elevatedButtonTextStyle,
      disabledElevatedButtonTextStyle: disabledElevatedButtonTextStyle ??
          this.disabledElevatedButtonTextStyle,
      outlineButtonTextStyle:
      outlineButtonTextStyle ?? this.outlineButtonTextStyle,
      disabledOutlinedButtonTextStyle: disabledOutlinedButtonTextStyle ??
          this.disabledOutlinedButtonTextStyle,
      paginationBgColor: paginationBgColor ?? this.paginationBgColor,
      paginationTextColor: paginationTextColor ?? this.paginationTextColor,
    );
  }

  @override
  CraveButtonThemeExtension lerp(CraveButtonThemeExtension? other, double t) {
    if (other is! CraveButtonThemeExtension) {
      return this;
    }
    return CraveButtonThemeExtension(
      paginationBgColor:
      Color.lerp(paginationBgColor, other.paginationBgColor, t),
      paginationTextColor:
      Color.lerp(paginationTextColor, other.paginationTextColor, t),
      radioBorderSideColor:
      Color.lerp(radioBorderSideColor, other.radioBorderSideColor, t),
      radioActiveSideColor:
      Color.lerp(radioActiveSideColor, other.radioActiveSideColor, t),
      textButtonTextStyle:
      TextStyle.lerp(textButtonTextStyle, other.textButtonTextStyle, t),
      disabledTextButtonTextStyle: TextStyle.lerp(
          disabledTextButtonTextStyle, other.disabledTextButtonTextStyle, t),
      elevatedButtonTextStyle: TextStyle.lerp(
          elevatedButtonTextStyle, other.elevatedButtonTextStyle, t),
      disabledElevatedButtonTextStyle: TextStyle.lerp(
          disabledElevatedButtonTextStyle,
          other.disabledElevatedButtonTextStyle,
          t),
      outlineButtonTextStyle: TextStyle.lerp(
          outlineButtonTextStyle, other.outlineButtonTextStyle, t),
      disabledOutlinedButtonTextStyle: TextStyle.lerp(
          disabledOutlinedButtonTextStyle,
          other.disabledOutlinedButtonTextStyle,
          t),
    );
  }
}

CraveButtonThemeExtension craveButtonThemeExtention(BuildContext context) {
  return Theme.of(context).extension<CraveButtonThemeExtension>()!;
}
