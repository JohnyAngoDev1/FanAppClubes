import 'dart:io';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/services/image_fix_service.dart';
import 'package:fan_app_base/services/image_picker_service.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:share_plus/share_plus.dart';

class GlobalNavigator {
  static bool _isPickingImage = false;
  static Future<void> showBasicAlert(
    String title,
    String message,
    String acceptText,
  ) async {
    await showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: robotoTitleMediumStyle(context, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        content: Text(
          message,
          style: robotoBodySmallStyle(context, fontWeight: FontWeight.w400),
          textAlign: TextAlign.center,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              acceptText,
              style: robotoBodyMediumStyle(
                context,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void showAlertWithCustomContent(
    Widget content,
    String title,
    String acceptText,
  ) {
    showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => PlatformAlertDialog(
        title: Text(title),
        content: content,
        actions: [
          PlatformDialogAction(
            child: Text(acceptText),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  static void showBasicAlertWithCustomTitle(
    String message,
    String title,
    String okText,
  ) {
    showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => PlatformAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          PlatformDialogAction(
            child: Text(okText),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  static Future<void> showAlertConfirmation(
    String title,
    String message,
    PlatformDialogAction cancelButton,
    PlatformDialogAction acceptButton,
  ) async {
    await showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: robotoTitleMediumStyle(context, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        contentPadding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        content: Text(
          message,
          style: robotoBodySmallStyle(context, fontWeight: FontWeight.w400),
          textAlign: TextAlign.center,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: cancelButton.onPressed,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: cancelButton.child!,
          ),
          TextButton(
            onPressed: acceptButton.onPressed,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: acceptButton.child!,
          ),
        ],
      ),
    );
  }

  static Future<void> showActionConfirmation(
    String title,
    String message,
    PlatformDialogAction acceptButton,
  ) async {
    await showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: robotoTitleMediumStyle(context, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        content: Text(
          message,
          style: robotoBodySmallStyle(context, fontWeight: FontWeight.w400),
          textAlign: TextAlign.center,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: acceptButton.onPressed,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: acceptButton.child!,
          ),
        ],
      ),
    );
  }

  static void showAConfirmation(
    String title,
    String message,
    String negativeText,
    PlatformDialogAction acceptButton,
  ) {
    showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => PlatformAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          PlatformDialogAction(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: Text(negativeText),
          ),
          acceptButton,
        ],
      ),
    );
  }

  // static Future<XFile?> imagePickerAlert() async {
  //   return await showDialog(
  //     context: navigatorKey.currentContext!,
  //     barrierDismissible: true,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  //         title: const Text("Por favor, seleccione la fuente de la imagen"),
  //         content: SizedBox(
  //           height: MediaQuery.of(context).size.height / 6,
  //           child: Column(
  //             children: [
  //               ElevatedButton(
  //                 style: ButtonStyle(
  //                   backgroundColor: WidgetStatePropertyAll<Color>(
  //                     hexOrRGBToColor("#3253A9"),
  //                   ),
  //                 ),
  //                 onPressed: () async {
  //                   final navigatorState = Navigator.of(context);
  //                   ImagePickerService.getImageFromCamera().then((image) {
  //                     if (image != null) {
  //                       navigatorState.pop(image);
  //                     } else {
  //                       navigatorState.pop();
  //                     }
  //                   });
  //                 },
  //                 child: const Row(
  //                   children: [
  //                     Icon(Icons.camera_alt, color: Colors.white),
  //                     SizedBox(width: 10),
  //                     Text(
  //                       "Desde la cámara",
  //                       style: TextStyle(color: Colors.white),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               ElevatedButton(
  //                 style: ButtonStyle(
  //                   backgroundColor: WidgetStatePropertyAll<Color>(
  //                     hexOrRGBToColor("#3253A9"),
  //                   ),
  //                 ),
  //                 onPressed: () async {
  //                   final navigatorState = Navigator.of(context);
  //                   ImagePickerService.getImageFromGallery().then((image) {
  //                     if (context.mounted && image != null) {
  //                       navigatorState.pop(image);
  //                     } else {
  //                       navigatorState.pop();
  //                     }
  //                   });
  //                 },
  //                 child: const Row(
  //                   children: [
  //                     Icon(Icons.image, color: Colors.white),
  //                     SizedBox(width: 10),
  //                     Text(
  //                       "Desde la galería",
  //                       style: TextStyle(color: Colors.white),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  static Future<XFile?> imagePickerCropperAlertClassic(
    double ratioX,
    double ratioY,
  ) async {
    return await showPlatformDialog(
      context: navigatorKey.currentContext!,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: const Text("Por favor, ingrese una imagen"),
          content: SizedBox(
            height: MediaQuery.of(context).size.height / 6,
            child: Column(
              children: [
                ElevatedButton.icon(
                  style: GlobalWidgets.elevatedButtonStyleWithPrimaryColor,
                  onPressed: _isPickingImage
                      ? null
                      : () async {
                          if (_isPickingImage) return;
                          _isPickingImage = true;
                          final navigatorState = Navigator.of(context);
                          try {
                            final image =
                                await ImagePickerService.getImageFromCamera();
                            if (image != null) {
                              navigatorState.pop(XFile(image.path));
                            } else {
                              navigatorState.pop();
                            }
                          } catch (e) {
                            navigatorState.pop();
                          } finally {
                            _isPickingImage = false;
                          }
                        },
                  icon: const Icon(Icons.camera_alt, color: Colors.white),
                  label: const Text(
                    "Desde la cámara",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                ElevatedButton.icon(
                  style: GlobalWidgets.elevatedButtonStyleWithPrimaryColor,
                  onPressed: _isPickingImage
                      ? null
                      : () async {
                          if (_isPickingImage) return;
                          _isPickingImage = true;
                          final navigatorState = Navigator.of(context);
                          try {
                            final image =
                                await ImagePickerService.getImageFromGallery();
                            if (image != null) {
                              navigatorState.pop(XFile(image.path));
                            } else {
                              navigatorState.pop();
                            }
                          } catch (e) {
                            navigatorState.pop();
                          } finally {
                            _isPickingImage = false;
                          }
                        },
                  icon: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Desde la galería",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<XFile?> imagePickerCropperModal(
    double ratioX,
    double ratioY,
  ) async {
    return await showModalBottomSheet(
      context: navigatorKey.currentContext!,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height / 4,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Editar foto de perfil",
                    style: robotoTitleMediumStyle(context),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    leading: const Icon(Icons.add_photo_alternate_outlined),
                    title: const Text(
                      "Seleccionar de la galería",
                      style: TextStyle(fontSize: 14),
                    ),
                    onTap: _isPickingImage
                        ? null
                        : () async {
                            if (_isPickingImage) return;
                            _isPickingImage = true;
                            final navigatorState = Navigator.of(context);
                            try {
                              final image =
                                  await ImagePickerService.getImageFromGallery();
                              if (image != null) {
                                navigatorState.pop(XFile(image.path));
                              } else {
                                navigatorState.pop();
                              }
                            } catch (e) {
                              navigatorState.pop();
                            } finally {
                              _isPickingImage = false;
                            }
                          },
                  ),
                  ListTile(
                    leading: const Icon(Icons.add_a_photo_outlined),
                    title: const Text(
                      "Tomar una foto",
                      style: TextStyle(fontSize: 14),
                    ),
                    onTap: _isPickingImage
                        ? null
                        : () async {
                            if (_isPickingImage) return;
                            _isPickingImage = true;
                            final navigatorState = Navigator.of(context);
                            try {
                              final image =
                                  await ImagePickerService.getImageFromCamera();
                              if (image != null) {
                                final imageFile = File(image.path);
                                final fixedFile =
                                    await fixImageOrientationAndSave(imageFile);
                                navigatorState.pop(XFile(fixedFile.path));
                              } else {
                                navigatorState.pop();
                              }
                            } catch (e) {
                              navigatorState.pop();
                            } finally {
                              _isPickingImage = false;
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
