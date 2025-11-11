import 'package:fan_app_base/extensions/string_extensions.dart';
import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/domain/models/sponsor.dart';
import 'package:fan_app_base/src/presentation/providers/company/company_provider.dart';
import 'package:fan_app_base/src/presentation/providers/profile/sponsors_provider.dart';
import 'package:fan_app_base/src/presentation/ui/settings/settings_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:icons_plus/icons_plus.dart';

import '../subscriptions/subscriptions_screen.dart';

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({super.key, required this.user});

  final User user;

  @override
  ProfileViewState createState() => ProfileViewState();
}

class ProfileViewState extends ConsumerState<ProfileView> {
  User get user => widget.user;
  Abonado? get abonado => user.abonado;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final sponsorsAsync = ref.watch(sponsorsProvider);
    final companySubscriptionsEnabled = ref.watch(
      companySubscriptionsEnabledProvider,
    );

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightModeBackground,
        // title: const Text("Perfil"),
        actions: [
          if (companySubscriptionsEnabled)
            IconButton(
              icon: const Icon(Bootstrap.person_add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SubscriptionsScreen(userData: widget.user),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Bootstrap.gear),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SettingsScreen(user: widget.user),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: size.height * 0.5,
                width: size.width,
                decoration: BoxDecoration(
                  color: abonado != null
                      ? hexOrRGBToColor(abonado!.abono.color)
                      : AppTheme.cardsBackground,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 3,
                      spreadRadius: 1,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _cardHeader(),
                    const SizedBox(height: 30),
                    SharedService.photoUrl == ""
                        ? CircleAvatar(
                            radius: size.height * 0.06,
                            backgroundColor: AppTheme.lightModeBlue,
                            backgroundImage: AssetImage(
                              'assets/images/fan_app_user.png',
                            ),
                          )
                        : SizedBox(
                            width: size.height * 0.12,
                            height: size.height * 0.12,
                            child: PredefinedImage(
                              imgUrl: SharedService.photoUrl,
                              imgId: SharedService.uuid,
                              cacheKey: SharedService.userUpdatedAt,
                              circular: true,
                              imgAsset: 'assets/images/fan_app_user.png',
                            ),
                          ),
                    const SizedBox(height: 5),
                    FittedBox(
                      child: Text(
                        "${SharedService.nombres.capitalize()} ${SharedService.apellidos.capitalize()}",
                        style: robotoTitleMediumStyle(
                          context,
                          fontWeight: abonado != null
                              ? FontWeight.w500
                              : FontWeight.normal,
                          color: abonado != null ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    Text(
                      SharedService.email,
                      style: robotoLabelLargeStyle(
                        context,
                        fontWeight: abonado != null
                            ? FontWeight.w400
                            : FontWeight.w300,
                        color: abonado != null ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Tipo cliente",
                              style: robotoLabelMediumStyle(
                                context,
                                color: abonado != null
                                    ? Colors.white
                                    : Colors.grey.shade700,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              abonado != null
                                  ? abonado!.abono.nombre.capitalize()
                                  : "Hincha no abonado",
                              style: robotoLabelLargeStyle(
                                context,
                                fontWeight: FontWeight.w700,
                                color: abonado != null
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Número de ID",
                              style: robotoLabelMediumStyle(
                                context,
                                color: abonado != null
                                    ? Colors.white
                                    : Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.numDocumento,
                              style: robotoLabelLargeStyle(
                                context,
                                fontWeight: FontWeight.w700,
                                color: abonado != null
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    abonado == null
                        ? companySubscriptionsEnabled
                              ? ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.lightModeBlue,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 30,
                                      vertical: 10,
                                    ),
                                    disabledBackgroundColor:
                                        AppTheme.lightModeBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SubscriptionsScreen(
                                        userData: widget.user,
                                      ),
                                    ),
                                  ),
                                  icon: Icon(
                                    Icons.sports_soccer,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    "Subir de plan a Abonado",
                                    style: robotoLabelLargeStyle(
                                      context,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink()
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Emitido el",
                                    style: robotoLabelMediumStyle(
                                      context,
                                      color: abonado != null
                                          ? Colors.white
                                          : Colors.grey.shade700,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subscriptionReadableDate(
                                      abonado!.abono.dateStartSuscriber,
                                    ),
                                    style: robotoLabelLargeStyle(
                                      context,
                                      fontWeight: FontWeight.w700,
                                      color: abonado != null
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "Expira en",
                                    style: robotoLabelMediumStyle(
                                      context,
                                      color: abonado != null
                                          ? Colors.white
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subscriptionReadableDate(
                                      abonado!.abono.dateEndSuscriber,
                                    ),
                                    style: robotoLabelLargeStyle(
                                      context,
                                      fontWeight: FontWeight.w700,
                                      color: abonado != null
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Beneficios del plan de abonados",
                style: robotoLabelLargeStyle(context),
              ),
              const SizedBox(height: 10),
              sponsorsAsync.when(
                data: (sponsors) {
                  // Grid responsivo de 4 columnas; cada tarjeta se adapta al ancho disponible
                  return GridView.builder(
                    itemCount: sponsors.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1, // cuadradas
                        ),
                    itemBuilder: (context, index) {
                      final sponsor = sponsors[index];
                      return GestureDetector(
                        onTap: () => _showSponsorDetails(sponsor),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: PredefinedImage(
                            cacheKey: sponsor.updatedAt.toIso8601String(),
                            fit: BoxFit.cover,
                            imgUrl: sponsor.logo,
                            imgId: sponsor.id,
                            imgAsset: 'assets/images/team_logo.png',
                          ),
                        ),
                      );
                    },
                  );
                },
                error: (error, _) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Error al cargar beneficios",
                          style: robotoLabelLargeStyle(context),
                        ),
                        Text(
                          "Intenta nuevamente más tarde",
                          style: robotoLabelMediumStyle(
                            context,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loading: () {
                  return const Center(child: CircularProgressIndicator());
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Row _cardHeader() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(4),
            child: Image.asset(
              'assets/images/team_logo.png', // Cambia la ruta según tu imagen
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            "Sociedad\nDeportivo Quito",
            style: robotoLabelLargeStyle(
              context,
              fontWeight: abonado != null ? FontWeight.w700 : FontWeight.w400,
              color: abonado != null ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),

      Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            "Status",
            style: robotoLabelMediumStyle(
              context,
              color: abonado != null ? Colors.white : Colors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Activo",
            style: robotoLabelLargeStyle(
              context,
              fontWeight: FontWeight.w700,
              color: abonado != null ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    ],
  );

  void _showSponsorDetails(Sponsor sponsor) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: PredefinedImage(
                      fit: BoxFit.contain,
                      cacheKey: sponsor.updatedAt.toIso8601String(),
                      imgUrl: sponsor.logo,
                      imgId: sponsor.id,
                      imgAsset: 'assets/images/team_logo.png',
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Título del sponsor
                Text(
                  sponsor.title,
                  style: robotoTitleMediumStyle(
                    context,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 5),

                // Subtítulo del sponsor
                if (sponsor.subTitle.isNotEmpty) ...[
                  Text(
                    sponsor.subTitle,
                    style: robotoTitleSmallStyle(
                      context,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                ],

                // Descripción del sponsor
                if (sponsor.description.isNotEmpty) ...[
                  Text(
                    sponsor.description,
                    style: robotoLabelMediumStyle(
                      context,
                      color: Colors.grey.shade700,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: null,
                  ),
                ],

                const SizedBox(height: 20),

                // Botón de acción
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.lightModeBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Listo',
                      style: robotoLabelLargeStyle(
                        context,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
