import 'dart:developer';
import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateScreen extends StatefulWidget {
  const UpdateScreen({
    super.key,
    required this.storeUrl,
    required this.storeVersion,
  });

  final String storeUrl;
  final String storeVersion;
  static const String name = '/update';

  @override
  State<UpdateScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<UpdateScreen> {
  Future<void> _launchUrl() async {
    final storeUrl = Uri.parse(widget.storeUrl);
    log(storeUrl.toString());
    if (!await launchUrl(storeUrl, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.lightModeErrorRed,
          content: Text(
            'No se pudo realizar la conexión con la tienda, revise su conexión a Internet e inténtelo de nuevo.',
            style: robotoStyle(400, 14, color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Nueva actualización disponible',
                style: robotoTitleLargeStyle(
                  context,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Image.asset(
                'assets/images/${Global.clubKey}/team_logo.png',
                height: 175,
              ),
              const SizedBox(height: 20),
              Text(
                'Versión de la tienda',
                style: robotoTitleSmallStyle(
                  context,
                  fontWeight: FontWeight.w300,
                ),
              ),
              Text(
                'v:${widget.storeVersion}',
                style: robotoTitleSmallStyle(
                  context,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                SharedService.storeReleaseNotes.isNotEmpty
                    ? SharedService.storeReleaseNotes
                    : 'Tenemos una nueva actualización para ti, por favor actualiza la aplicación para continuar.',
                style: robotoBodyMediumStyle(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightModeBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 13,
                    ),
                    disabledBackgroundColor: AppTheme.lightModeBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => _launchUrl(),
                  icon: Icon(
                    Icons.system_update_alt_outlined,
                    color: AppTheme.lightModeBackground,
                  ),
                  label: Text(
                    'Actualizar ahora',
                    style: robotoStyle(
                      600,
                      15,
                      color: AppTheme.lightModeBackground,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
