import 'package:flutter/material.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.mainColor,
    required this.accentColor,
    required this.textColor,
    required this.palette,
    required this.progressFilled,
    required this.snackbarBackground,
    required this.tabBarBackground,
    required this.tabBarActive,
    required this.tabBarInactive,
    required this.enabledBorderColor,
    required this.labelTextColor,
    required this.labelWidgetColor,
    required this.stepperActiveFillColor,
    required this.stepperInactiveFillColor,
    required this.switchDefaultActive,
    required this.switchDefaultInactive,
    required this.switchHoverActive,
    required this.switchHoverInactive,
    required this.swithDisabledActive,
    required this.swithDisabledInactive,
    required this.dashboardBackground,
    required this.boxShadow,
    required this.contrast,
  });

  final Color? mainColor;
  final Color? accentColor;
  final Color? textColor;
  final Color? palette;
  final Color? progressFilled;
  final Color? snackbarBackground;
  final Color? tabBarBackground;
  final Color? tabBarActive;
  final Color? tabBarInactive;
  final Color? enabledBorderColor;
  final Color? labelTextColor;
  final Color? labelWidgetColor;
  final Color? stepperActiveFillColor;
  final Color? stepperInactiveFillColor;
  final Color? switchDefaultActive;
  final Color? switchDefaultInactive;
  final Color? switchHoverActive;
  final Color? switchHoverInactive;
  final Color? swithDisabledActive;
  final Color? swithDisabledInactive;
  final Color? dashboardBackground;
  final Color? boxShadow;
  final Color? contrast;

  @override
  AppThemeExtension copyWith({
    Color? mainColor,
    Color? accentColor,
    Color? textColor,
    Color? palette,
    Color? progressFilled,
    Color? oil,
    Color? snackbarBackground,
    Color? tabBarBackground,
    Color? tabBarActive,
    Color? tabBarInactive,
    Color? enabledBorderColor,
    Color? labelTextColor,
    Color? labelWidgetColor,
    Color? stepperActiveFillColor,
    Color? stepperInactiveFillColor,
    Color? switchDefaultActive,
    Color? switchDefaultInactive,
    Color? switchHoverActive,
    Color? switchHoverInactive,
    Color? swithDisabledActive,
    Color? swithDisabledInactive,
    Color? dashboardBackground,
    Color? boxShadow,
    Color? contrast,
  }) {
    return AppThemeExtension(
      mainColor: mainColor ?? this.mainColor,
      accentColor: accentColor ?? this.accentColor,
      textColor: textColor ?? this.textColor,
      palette: palette ?? this.palette,
      progressFilled: progressFilled ?? this.progressFilled,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      tabBarBackground: tabBarBackground ?? this.tabBarBackground,
      tabBarActive: tabBarActive ?? this.tabBarActive,
      tabBarInactive: tabBarInactive ?? this.tabBarInactive,
      enabledBorderColor: enabledBorderColor ?? this.enabledBorderColor,
      labelTextColor: labelTextColor ?? this.labelTextColor,
      labelWidgetColor: labelWidgetColor ?? this.labelWidgetColor,
      stepperActiveFillColor:
      stepperActiveFillColor ?? this.stepperActiveFillColor,
      stepperInactiveFillColor:
      stepperInactiveFillColor ?? this.stepperInactiveFillColor,
      switchDefaultActive: switchDefaultActive ?? this.switchDefaultActive,
      switchDefaultInactive:
      switchDefaultInactive ?? this.switchDefaultInactive,
      switchHoverActive: switchHoverActive ?? this.switchHoverActive,
      switchHoverInactive: switchHoverInactive ?? this.switchHoverInactive,
      swithDisabledActive: swithDisabledActive ?? this.swithDisabledActive,
      swithDisabledInactive:
      swithDisabledInactive ?? this.swithDisabledInactive,
      dashboardBackground: dashboardBackground ?? this.dashboardBackground,
      boxShadow: boxShadow ?? this.boxShadow,
      contrast: contrast ?? this.contrast,
    );
  }

  @override
  AppThemeExtension lerp(AppThemeExtension? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return AppThemeExtension(
      mainColor: Color.lerp(mainColor, other.mainColor, t),
      accentColor: Color.lerp(accentColor, other.accentColor, t),
      textColor: Color.lerp(textColor, other.textColor, t),
      palette: Color.lerp(palette, other.palette, t),
      progressFilled: Color.lerp(progressFilled, other.progressFilled, t),
      snackbarBackground:
      Color.lerp(snackbarBackground, other.snackbarBackground, t),
      tabBarBackground: Color.lerp(tabBarBackground, other.tabBarBackground, t),
      tabBarActive: Color.lerp(tabBarActive, other.tabBarActive, t),
      tabBarInactive: Color.lerp(tabBarInactive, other.tabBarInactive, t),
      enabledBorderColor:
      Color.lerp(enabledBorderColor, other.enabledBorderColor, t),
      labelTextColor: Color.lerp(labelTextColor, other.labelTextColor, t),
      labelWidgetColor: Color.lerp(labelWidgetColor, other.labelWidgetColor, t),
      stepperActiveFillColor:
      Color.lerp(stepperActiveFillColor, other.stepperActiveFillColor, t),
      stepperInactiveFillColor: Color.lerp(
          stepperInactiveFillColor, other.stepperInactiveFillColor, t),
      switchDefaultActive:
      Color.lerp(switchDefaultActive, other.switchDefaultActive, t),
      switchDefaultInactive:
      Color.lerp(switchDefaultInactive, other.switchDefaultInactive, t),
      switchHoverActive:
      Color.lerp(switchHoverActive, other.switchHoverActive, t),
      switchHoverInactive:
      Color.lerp(switchHoverInactive, other.switchHoverInactive, t),
      swithDisabledActive:
      Color.lerp(swithDisabledActive, other.swithDisabledActive, t),
      swithDisabledInactive:
      Color.lerp(swithDisabledInactive, other.swithDisabledInactive, t),
      dashboardBackground:
      Color.lerp(dashboardBackground, other.dashboardBackground, t),
      boxShadow: Color.lerp(boxShadow, other.boxShadow, t),
      contrast: Color.lerp(contrast, other.contrast, t),
    );
  }
}

AppThemeExtension craveTheme(BuildContext context) {
  return Theme.of(context).extension<AppThemeExtension>()!;
}
