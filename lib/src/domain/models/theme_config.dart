// theme_config.dart
import 'dart:ui';

import 'package:fan_app_base/helpers/hex_color.dart';

class ThemeConfig {
  final Color primary;
  final Color secondary;
  final Color backgroundColor;
  final String splashUrl;

  ThemeConfig({
    required this.primary,
    required this.secondary,
    required this.backgroundColor,
    required this.splashUrl,
  });

  factory ThemeConfig.fromJson(Map<String, dynamic> json) {
    return ThemeConfig(
      primary: hexOrRGBToColor(json['button_primary_color']),
      secondary: hexOrRGBToColor(json['button_secondary_color']),
      backgroundColor: hexOrRGBToColor(json['background_color']),
      splashUrl: json['splash'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'splash': splashUrl,
    'button_primary_color':
        '#${primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
    'button_secondary_color':
        '#${secondary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
    'background_color':
        '#${backgroundColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
  };
}
