import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

/// Brand theme colors and styles based on bubltown reference app
class BrandTheme {
  // Primary Colors
  static Color keyLight = const Color(0xFFFFFFFF);
  static Color keyDark = HexColor('#142131');
  static Color brandBg = HexColor('#040081'); // Primary brand color
  static Color brandLight = HexColor('#7E98FD');

  // Shadow Colors
  static Color shadowGrey = const Color(0xFF9E9E9E);
  static Color shadowDark = const Color(0xFF424242);
  static Color shadwoAsh = const Color(0xFFE0E0E0);

  // Social Media Colors
  static Color facebook = HexColor('#1877F2');

  // Font Weights
  static FontWeight bold = FontWeight.bold;
  static FontWeight normal = FontWeight.normal;

  // Brand Font
  static String brandFont = "Raleway";

  // Light Theme
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    useMaterial3: false,
    scaffoldBackgroundColor: keyLight,
    primaryColor: brandBg,
    colorScheme: ColorScheme.light(
      primary: brandBg.withValues(alpha: 0.4),
      secondary: brandBg.withValues(alpha: 0.4),
      surface: keyLight,
    ),
    fontFamily: brandFont,
  );

  // Dark Theme
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: false,
    scaffoldBackgroundColor: keyDark,
    primaryColor: brandBg,
    colorScheme: ColorScheme.dark(
      primary: brandBg.withValues(alpha: 0.6),
      secondary: brandBg.withValues(alpha: 0.6),
      surface: keyDark,
    ),
    fontFamily: brandFont,
  );
}
