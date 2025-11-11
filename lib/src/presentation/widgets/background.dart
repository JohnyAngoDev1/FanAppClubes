// import 'package:flutter/widgets.dart';

// class Background extends StatelessWidget {
//   const Background({
//     super.key,
//     required this.child,
//     this.showTopLeftCircle = false,
//     this.showBottomRightCircle = true,
//     required this.screenHeight,
//     required this.screenWidth,
//   });

//   final Widget child;
//   final bool showTopLeftCircle;
//   final bool showBottomRightCircle;
//   final double screenHeight;
//   final double screenWidth;

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         if (showTopLeftCircle)
//           Positioned(
//             top: 74,
//             left: -85,
//             child: circle(122, hexOrRGBToColor('#7A7A7B52')),
//           ),
//         if (showBottomRightCircle)
//           Positioned(
//             top: screenHeight * 0.9,
//             right: -75,
//             child: circle(122, hexOrRGBToColor('#7A7A7B52')),
//           ),
//         Positioned(
//           top: screenHeight * 0.8,
//           left: -85,
//           child: RotationTransition(
//             turns: const AlwaysStoppedAnimation(27.09 / 360),
//             child: unfilledSquare(
//               181,
//               lightModePrimaryColorLowShade,
//               borderWidth: 2,
//             ),
//           ),
//         ),
//         Positioned(
//           top: screenHeight * 0.8,
//           left: -85,
//           child: unfilledSquare(
//             181,
//             lightModePrimaryColorLowShade,
//             borderWidth: 2,
//           ),
//         ),
//         Positioned(
//           top: -155,
//           left: 207,
//           child: circle(354, lightModePrimaryColorLowShade),
//         ),
//         Positioned(
//           top: -52,
//           left: 156,
//           child: unfilledCircle(
//             276,
//             lightModePrimaryColorLowShade,
//             borderWidth: 2,
//           ),
//         ),
//         child,
//       ],
//     );
//   }
// }
