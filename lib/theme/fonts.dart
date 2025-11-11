import 'package:fan_app_base/extensions/responsive_extensions.dart';
import 'package:flutter/material.dart';

TextStyle robotoStyle(
  int weight,
  double size, {
  Color color = Colors.black,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.values.firstWhere(
      (element) => element.value == weight,
    ),
    fontSize: size,
    color: color,
    decoration: decoration,
    decorationColor: color,
  );
}

TextStyle robotoStyleWithUnderline(
  int weight,
  double size, {
  Color color = Colors.black,
  Color underlineColor = Colors.black,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.values.firstWhere(
      (element) => element.value == weight,
    ),
    fontSize: size,
    color: color,
    decoration: TextDecoration.underline,
    decorationColor: underlineColor,
  );
}

TextStyle robotoStyleWithLetterSpacing(
  int weight,
  double size,
  double letterSpacing, {
  Color color = Colors.black,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.values.firstWhere(
      (element) => element.value == weight,
    ),
    fontSize: size,
    color: color,
    letterSpacing: letterSpacing,
    decoration: TextDecoration.none,
  );
}

TextStyle robotoTitleLargeStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(24),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoTitleMediumStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(20),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoTitleSmallStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(16),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoBodyLargeStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(18),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoBodyMediumStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(16),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoBodySmallStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(14),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoLabelLargeStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(14),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoLabelMediumStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
  double height = 1.2,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    height: height,
    fontWeight: fontWeight,
    fontSize: context.sp(12),
    color: color,
    decoration: decoration,
  );
}

TextStyle robotoLabelSmallStyle(
  BuildContext context, {
  Color color = Colors.black,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration decoration = TextDecoration.none,
}) {
  return TextStyle(
    fontFamily: 'Roboto',
    fontWeight: fontWeight,
    fontSize: context.sp(10),
    color: color,
    decoration: decoration,
  );
}
