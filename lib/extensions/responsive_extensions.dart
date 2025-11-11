import 'package:flutter/material.dart';

extension ResponsiveExtension on BuildContext {
  static const baseWidth = 412.0;
  static const baseHeight = 892.0;

  double get _screenWidth => MediaQuery.of(this).size.width;
  double get _screenHeight => MediaQuery.of(this).size.height;

  double hPercent(double percent) => hp(baseHeight * percent / 100);
  double wPercent(double percent) => wp(baseWidth * percent / 100);
  double wp(double px) => (_screenWidth / baseWidth) * px;
  double hp(double px) => (_screenHeight / baseHeight) * px;
  double sp(double px) =>
      ((_screenWidth + _screenHeight) / (baseWidth + baseHeight)) * px;
}
