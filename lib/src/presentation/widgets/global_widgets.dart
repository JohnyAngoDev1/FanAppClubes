import 'package:cached_network_image/cached_network_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/http_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';

class GlobalWidgets {
  static EdgeInsets pagePadding() {
    return const EdgeInsets.only(left: 16, right: 16, top: 8);
    // TODO: Consider bottom padding for devices with gesture navigation
    // return EdgeInsets.only(
    //   left: 16,
    //   right: 16,
    //   top: 8,
    //   bottom: MediaQuery.of(navigatorKey.currentContext!).viewPadding.bottom,
    // );
  }

  static Future<bool> showConfirmationModal(
    BuildContext context, {
    String title = '¿Desea eliminar?',
    String content = '¿Está seguro de que desea eliminar este elemento?',
    String confirmText = 'Eliminar',
    String cancelText = 'Cancelar',
    Widget icon = const Icon(CupertinoIcons.delete, color: Colors.red),
    double height = 200,
  }) async {
    final cs = ColorScheme.of(context);
    return await showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewPadding.bottom,
              ),
              child: SizedBox(
                height: height, //size.height * 0.35,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      icon,
                      const SizedBox(height: 10),
                      Text(
                        title,
                        style: robotoTitleMediumStyle(
                          context,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        content,
                        textAlign: TextAlign.center,
                        style: robotoBodySmallStyle(
                          context,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cs.primary,
                          ),
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            confirmText,
                            style: robotoTitleSmallStyle(
                              context,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        //cancel button
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cs.secondary,
                          ),
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(
                            cancelText,
                            style: robotoTitleSmallStyle(
                              context,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ) ??
        false;
  }

  static SizedBox circularProgressIndicator({
    Color color = Colors.black,
    double radius = 20,
  }) {
    return SizedBox(
      width: radius,
      height: radius,
      child: FittedBox(
        child: PlatformCircularProgressIndicator(
          cupertino: (_, _) => CupertinoProgressIndicatorData(color: color),
          material: (_, _) => MaterialProgressIndicatorData(
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ),
    );
  }

  static Widget predefinedImage(
    String imgUrl,
    String imgId,
    String imgAsset, {
    bool circular = false,
    String? cacheKey,
  }) {
    if (imgUrl == '') {
      return Container(
        padding: circular ? const EdgeInsets.all(5) : null,
        decoration: BoxDecoration(
          color: AppTheme.lightModeBackground,
          shape: circular ? BoxShape.circle : BoxShape.rectangle,
        ),
        child: Image.asset(imgAsset),
      );
    }

    return FutureBuilder<bool>(
      future: HttpUtils.checkResourceExists(imgUrl),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data!) {
          return Container(
            decoration: BoxDecoration(
              color: AppTheme.lightModeBackground,
              shape: circular ? BoxShape.circle : BoxShape.rectangle,
              image: DecorationImage(
                image: CachedNetworkImageProvider(
                  imgUrl,
                  cacheKey: cacheKey ?? imgId,
                ),
                fit: BoxFit.contain,
              ),
            ),
          );
        } else {
          return Container(
            padding: circular ? const EdgeInsets.all(5) : null,
            decoration: BoxDecoration(
              color: AppTheme.lightModeBackground,
              shape: circular ? BoxShape.circle : BoxShape.rectangle,
            ),
            child: Image.asset(imgAsset),
          );
        }
      },
    );
  }

  static ButtonStyle elevatedButtonStyleWithPrimaryColor = ButtonStyle(
    backgroundColor: WidgetStatePropertyAll<Color>(
      AppTheme.lightModePrimaryColor,
    ),
    shadowColor: WidgetStatePropertyAll<Color>(AppTheme.lightModeGrey2),
    shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
    ),
  );
}
