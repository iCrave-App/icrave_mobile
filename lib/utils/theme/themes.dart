
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/theme/app_button_extension.dart';
import 'package:icrave_mobile/utils/theme/theme_extensions.dart';

ThemeData lightTheme(BuildContext context){

  Color black= CraveColors.black;

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

  return ThemeData(
    fontFamily: "Barlow",
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: black),
        bodyMedium: TextStyle(color: black),
        titleSmall: TextStyle(color: black),
        displayLarge: TextStyle(color: black),
        displayMedium: TextStyle(color: black),
        displaySmall: TextStyle(color: black),
        titleLarge: TextStyle(color: black),
        labelLarge: TextStyle(color: black),
      ),
    colorScheme: const ColorScheme.light(

    ),
    appBarTheme:  const AppBarTheme(
      backgroundColor: Colors.yellow,
      foregroundColor: Colors.black,
      titleTextStyle: TextStyle(color: Colors.black),
    ),
      datePickerTheme: const DatePickerThemeData(backgroundColor: CraveColors.reddish_orange),
     // dialogTheme: const DialogTheme(
      //   backgroundColor: Colors.white,
      //   // titleTextStyle: const TextStyle(
      //   //   color: CraveColors.oil_11,
      //   //   fontSize: 16,
      //   //   fontFamily: 'Inter',
      //   //   fontWeight: FontWeight.w700,
      //   // ),
      //   // contentTextStyle: const TextStyle(
      //   //   color: CraveColors.oil_11,
      //   //   fontSize: 14,
      //   //   fontFamily: 'Inter',
      //   //   fontWeight: FontWeight.w400,
      //   // ),
      // ),
      
      dialogBackgroundColor: Colors.yellow,
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CraveColors.dark_red,
        ),
      ),
      radioTheme: RadioThemeData(
          fillColor: WidgetStateProperty.resolveWith<Color?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return Colors.grey;
              }
              if (states.contains(WidgetState.selected)) {
                return CraveColors.reddish_orange;
              }
              return CraveColors.reddish_orange;
            },
          ),
          overlayColor: WidgetStateProperty.all(CraveColors.reddish_orange)),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStateProperty.all(const Size(100, 60)),
          backgroundColor: WidgetStateProperty.resolveWith(
                (Set<WidgetState> states) {
              return Colors.transparent;
            },
          ),
          side: WidgetStateProperty.resolveWith(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return const BorderSide(
                    color: CraveColors.deep_maroon,
                    width: 2.0,
                    style: BorderStyle.solid);
              }
              if (states.contains(WidgetState.hovered)) {
                return const BorderSide(
                    color: CraveColors.deep_maroon,
                    width: 1.0,
                    style: BorderStyle.solid);
              }
              if (states.contains(WidgetState.selected)) {
                return const BorderSide(
                    color: CraveColors.deep_maroon,
                    width: 1.0,
                    style: BorderStyle.solid);
              }

              return const BorderSide(
                  color: CraveColors.deep_maroon,
                  width: 2.0,
                  style: BorderStyle.solid);
            },
          ),
          animationDuration: const Duration(milliseconds: 300),
          overlayColor: WidgetStateProperty.all(
              CraveColors.reddish_orange), //change with your color
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStateProperty.all(const Size(100, 60)),
          backgroundColor: WidgetStateProperty.resolveWith(
                (Set<WidgetState> states) {   
              if (states.contains(WidgetState.disabled)) {
                return CraveColors.reddish_orange;
              }
              if (states.contains(WidgetState.hovered)) {
                return CraveColors.reddish_orange;
              }
              if (states.contains(WidgetState.selected)) {
                return CraveColors.reddish_orange;
              }

              return CraveColors.reddish_orange;
            },
          ),
          animationDuration: const Duration(milliseconds: 300),
          overlayColor: WidgetStateProperty.all(
              CraveColors.reddish_orange), //change with your color
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),

      extensions: <ThemeExtension<dynamic>>[
        AppThemeExtension(
          mainColor: CraveColors.reddish_orange,
          contrast: CraveColors.black,
          boxShadow: const Color(0x4cc7c7c7),
          dashboardBackground: Colors.white,
          palette: CraveColors?.colorpalette[0],
          accentColor: CraveColors.accentColor,
          textColor: CraveColors.black,
          progressFilled: CraveColors.progressFilled,
          snackbarBackground: Colors.white,
          tabBarBackground: Colors.white,
          tabBarActive: CraveColors.vibrant_yellow,
          tabBarInactive: CraveColors.charcoal,  // Replacing oil_05
          enabledBorderColor: CraveColors.dark_charcoal,  // Replacing oil_06
          labelTextColor: CraveColors.charcoal,  // Replacing oil_05
          labelWidgetColor: CraveColors.light_charcoal,  // Replacing oil_03
          stepperActiveFillColor: CraveColors.vibrant_yellow,
          stepperInactiveFillColor: CraveColors.warm_yellow,
          switchDefaultInactive: CraveColors.storm_medium,  // Replacing storm_04
          switchDefaultActive: CraveColors.vibrant_yellow,
          switchHoverInactive: CraveColors.storm_light,  // Replacing storm_05
          switchHoverActive: CraveColors.vibrant_yellow,
          swithDisabledInactive: CraveColors.storm_light,  // Replacing storm_03
          swithDisabledActive: CraveColors.vibrant_yellow, // Define sun_02 if missing
        ),

        const CraveButtonThemeExtension(
          textButtonTextStyle: TextStyle(
            color: CraveColors.deep_grey,  // Replacing oil_11
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
          disabledTextButtonTextStyle: TextStyle(
            color: CraveColors.light_charcoal,  // Replacing oil_04
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
          elevatedButtonTextStyle: TextStyle(
            color: CraveColors.deep_grey,  // Replacing oil_11
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
          disabledElevatedButtonTextStyle: TextStyle(
            color: CraveColors.btnLabelColor,
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
          outlineButtonTextStyle: TextStyle(
            color: CraveColors.deep_grey,  // Replacing oil_11
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
          disabledOutlinedButtonTextStyle: TextStyle(
            color: CraveColors.light_charcoal,  // Replacing oil_04
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
          radioBorderSideColor: CraveColors.dark_charcoal,  // Replacing oil_06
          radioActiveSideColor: CraveColors.vibrant_yellow,
          paginationBgColor: CraveColors.light_charcoal,  // Replacing oil_03
          paginationTextColor: Colors.black,
        )

      ]
  );
}


ThemeData darkTheme(BuildContext context){

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

  return ThemeData(
    fontFamily: "Barlow"
  );

}