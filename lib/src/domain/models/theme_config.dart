// theme_config.dart
import 'dart:ui';

import 'package:fan_app_base/helpers/hex_color.dart';

class ThemeConfig {
  final Color primary;
  final Color secondary;
  final Color backgroundColor;
  final String? splashUrl;
  final String? commercialName;
  final String? socialReason;
  final String? termsAndConditionsUrl;
  final String? dataPolicyUrl;
  final String? subscriberTitle;
  final String? subscriberDescription;

  ThemeConfig({
    required this.primary,
    required this.secondary,
    required this.backgroundColor,
    required this.termsAndConditionsUrl,
    required this.dataPolicyUrl,
    this.subscriberTitle,
    this.subscriberDescription,
    this.splashUrl,
    this.commercialName,
    this.socialReason,
  });

  factory ThemeConfig.fromJson(Map<String, dynamic> json) {
    return ThemeConfig(
      socialReason: json['razon_social'] ?? '',
      commercialName: json['nombre_comercial'] ?? '',
      splashUrl: json['splash'] ?? '',
      termsAndConditionsUrl: json['terminosycondiciones'],
      dataPolicyUrl: json['politicadedatos'],
      subscriberTitle: json['title_abonado'] ?? '',
      subscriberDescription: json['description_abonado'] ?? '',
      primary: hexOrRGBToColor(json['button_primary_color']),
      secondary: hexOrRGBToColor(json['button_secondary_color']),
      backgroundColor: hexOrRGBToColor(json['background_color']),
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
    'nombre_comercial': commercialName,
    'razon_social': socialReason,
    'terminosycondiciones': termsAndConditionsUrl,
    'politicadedatos': dataPolicyUrl,
    'title_abonado': subscriberTitle,
    'description_abonado': subscriberDescription,
  };
}
