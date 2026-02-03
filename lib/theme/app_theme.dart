import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static Color orange = hexOrRGBToColor("#E47E00");
  static Color lightModePrimaryColor = hexOrRGBToColor("#45474C");
  static Color lightModeSecondaryColor = hexOrRGBToColor("#C0FF00");
  static Color yellow = hexOrRGBToColor("#FFEB62");
  static Color green = hexOrRGBToColor("#CCFE51");
  static Color lightModeGreyDivider = hexOrRGBToColor("#CAC4D0");
  static Color lightModeSuccessGreen = hexOrRGBToColor("#48B300");
  static Color lightModePrimaryAccentColor = hexOrRGBToColor("#5CC0FF");
  static Color lightModePrimaryColorLowShade = hexOrRGBToColor("#E7E7FE");
  static Color profileButtonColor = hexOrRGBToColor("#D9D9D9");
  static Color lightModePrimaryColorLowestShade = hexOrRGBToColor("#F8F9FF");
  static Color lightModeTextFieldBackgroundColor = hexOrRGBToColor("#EBEBEB");
  static Color lightModeTextFieldPlaceholderColor = hexOrRGBToColor("#7F8083");
  static Color lightModeTextFieldTextColor = hexOrRGBToColor("#000000");
  static Color lightModeTextFieldDisabledTextColor = Colors.black12;
  static Color lightModeGrey = hexOrRGBToColor("#7F8083");
  static Color lightModeGrey2 = hexOrRGBToColor("#B3B3B3");
  static Color lightModeGrey3 = hexOrRGBToColor("#C9C9CA");
  static Color lightModeBlack = hexOrRGBToColor("#3B414B");
  static Color lightModeBackground = hexOrRGBToColor("#FAF9FF");
  static Color lightModeNotificationUnread = hexOrRGBToColor("#D9D9D9");
  static Color lightModeTextFieldLabelColor = lightModeBlack;
  static Color lightModeBoxShadowColor = hexOrRGBToColor("#CBD6FF");
  static Color lightModeBlue = hexOrRGBToColor("#455E91");
  static Color lightModeBlueEmphasis = hexOrRGBToColor("#007AFF");
  static Color lightModeWarning = hexOrRGBToColor("#FF0000");
  static Color lightModeIconsBlue = hexOrRGBToColor("#3253A9");
  static Color cardsBackground = hexOrRGBToColor("#EEEDF4");
  static Color lightModeLightBlue = hexOrRGBToColor("#DBE2F9");
  static Color lightModeTileActiveBlue = hexOrRGBToColor("#DFE1F9");
  static Color lightModeButtonsSecondary = hexOrRGBToColor("#D8E2FF");
  static Color lightModeButtonsTertiary = hexOrRGBToColor("#DBE2F9");
  static Color lightModeErrorRed = hexOrRGBToColor("#BA1A1A");
  static Color scaffoldTitleColor = hexOrRGBToColor("#1A1B20");
  static Color calendarSelectionDayColor = hexOrRGBToColor("#715573");
  static Color deunaButtonColor = hexOrRGBToColor("#00DCAD");

  static ThemeData lightModeAndroid = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      surface: Colors.white,
      primary: lightModePrimaryColor,
      secondary: lightModeSecondaryColor,
    ),
  );

  static ThemeData darkModeAndroid = ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      surface: Colors.grey.shade900,
      primary: hexOrRGBToColor("#3253A9"),
      secondary: Colors.grey.shade700,
    ),
  );

  CupertinoThemeData lightModeIOS = CupertinoThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.grey.shade300,
    primaryColor: hexOrRGBToColor("#3253A9"),
    barBackgroundColor: Colors.grey.shade100,
    primaryContrastingColor: Colors.grey.shade900,
  );

  CupertinoThemeData darkModeIOS = CupertinoThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.grey.shade900,
    primaryColor: Colors.grey.shade800,
    barBackgroundColor: Colors.grey.shade700,
    primaryContrastingColor: Colors.grey.shade100,
  );

  TextStyle scaffoldTitleStyle = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: scaffoldTitleColor,
    decoration: TextDecoration.none,
  );

  TextStyle scaffoldSubtitleStyle = TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: scaffoldTitleColor,
    decoration: TextDecoration.none,
  );

  TextStyle labelSmallStyle = TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w500,
    fontSize: 10,
    color: lightModeTextFieldLabelColor,
    decoration: TextDecoration.none,
  );
}
