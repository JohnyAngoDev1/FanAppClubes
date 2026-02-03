import 'package:fan_app_base/extensions/string_extensions.dart';
import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/domain/models/sponsor.dart';
import 'package:fan_app_base/src/presentation/providers/company/company_provider.dart';
import 'package:fan_app_base/src/presentation/providers/configs/configs_provider.dart';
import 'package:fan_app_base/src/presentation/providers/profile/sponsors_provider.dart';
import 'package:fan_app_base/src/presentation/ui/settings/settings_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'dart:math' as math;

import '../subscriptions/subscriptions_screen.dart';

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({super.key, required this.user});

  final User user;

  @override
  ProfileViewState createState() => ProfileViewState();
}

class ProfileViewState extends ConsumerState<ProfileView>
    with SingleTickerProviderStateMixin {
  User get user => widget.user;
  Abonado? get abonado => user.abonado;

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  bool _showQR = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleCard() {
    if (abonado == null) return; // Solo funciona si es abonado

    setState(() {
      _showQR = !_showQR;
    });

    if (_showQR) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    final sponsorsAsync = ref.watch(sponsorsProvider);
    final companySubscriptionsEnabled = ref.watch(
      companySubscriptionsEnabledProvider,
    );
    final commercialName = ref.watch(companyCommercialNameProvider);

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
              GestureDetector(
                onTap: _toggleCard,
                child: AnimatedBuilder(
                  animation: _flipAnimation,
                  builder: (context, child) {
                    final angle = _flipAnimation.value * math.pi;
                    final transform = Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle);

                    return Transform(
                      transform: transform,
                      alignment: Alignment.center,
                      child: angle >= math.pi / 2
                          ? Transform(
                              transform: Matrix4.identity()..rotateY(math.pi),
                              alignment: Alignment.center,
                              child: _buildCardBack(size),
                            )
                          : _buildCardFront(size, cs, commercialName),
                    );
                  },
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
                            imgAsset:
                                'assets/images/${Global.clubKey}/team_logo.png',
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

  Widget _buildCardFront(Size size, ColorScheme cs, String? commercialName) {
    return Container(
      height: size.height * 0.55,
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _cardHeader(commercialName),
          const SizedBox(height: 30),
          SharedService.photoUrl == ""
              ? CircleAvatar(
                  radius: size.height * 0.06,
                  backgroundColor: AppTheme.lightModeBlue,
                  backgroundImage: const AssetImage(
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
              fontWeight: abonado != null ? FontWeight.w400 : FontWeight.w300,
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
                    "Tipo ${abonado != null ? 'de abonado' : 'cliente'}",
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
                        ? abonado!.abono.nombre.toUpperCase()
                        : "Hincha no abonado",
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w700,
                      color: abonado != null ? Colors.white : Colors.black,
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
                      color: abonado != null ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),
          abonado == null
              ? ref.watch(companySubscriptionsEnabledProvider)
                    ? ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 10,
                          ),
                          disabledBackgroundColor: cs.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                SubscriptionsScreen(userData: widget.user),
                          ),
                        ),
                        icon: const Icon(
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
          const Spacer(),
          if (abonado != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.string(
                  '''<svg width="15" height="10" viewBox="0 0 15 10" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M5.25 9.75L4.2 8.7L5.5125 7.35C3.9125 7.1375 2.59375 6.7 1.55625 6.0375C0.51875 5.375 0 4.6125 0 3.75C0 2.7125 0.721875 1.82812 2.16563 1.09687C3.60938 0.365625 5.3875 0 7.5 0C9.6125 0 11.3906 0.365625 12.8344 1.09687C14.2781 1.82812 15 2.7125 15 3.75C15 4.525 14.5844 5.21875 13.7531 5.83125C12.9219 6.44375 11.8375 6.9 10.5 7.2V5.6625C11.4625 5.4125 12.2031 5.10313 12.7219 4.73438C13.2406 4.36562 13.5 4.0375 13.5 3.75C13.5 3.35 12.9656 2.875 11.8969 2.325C10.8281 1.775 9.3625 1.5 7.5 1.5C5.6375 1.5 4.17188 1.775 3.10313 2.325C2.03438 2.875 1.5 3.35 1.5 3.75C1.5 4.05 1.81875 4.40938 2.45625 4.82812C3.09375 5.24687 4 5.5625 5.175 5.775L4.2 4.8L5.25 3.75L8.25 6.75L5.25 9.75Z" fill="white"/></svg>''',
                ),
                const SizedBox(width: 8),
                Text(
                  "Ver QR",
                  style: robotoLabelLargeStyle(
                    context,
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildCardBack(Size size) {
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header con foto, nombre y correo
          Row(
            children: [
              // Foto de perfil
              SharedService.photoUrl == ""
                  ? CircleAvatar(
                      radius: size.height * 0.03,
                      backgroundColor: AppTheme.lightModeBlue,
                      backgroundImage: const AssetImage(
                        'assets/images/fan_app_user.png',
                      ),
                    )
                  : SizedBox(
                      width: size.height * 0.06,
                      height: size.height * 0.06,
                      child: PredefinedImage(
                        imgUrl: SharedService.photoUrl,
                        imgId: SharedService.uuid,
                        cacheKey: SharedService.userUpdatedAt,
                        circular: true,
                        imgAsset: 'assets/images/fan_app_user.png',
                      ),
                    ),
              const SizedBox(width: 12),
              // Nombre y correo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${SharedService.nombres.capitalize()} ${SharedService.apellidos.capitalize()}",
                      style: robotoTitleMediumStyle(
                        context,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      SharedService.email,
                      style: robotoLabelMediumStyle(
                        context,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tipo de abonado y Número de ID
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tipo de abonado",
                    style: robotoLabelSmallStyle(
                      context,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    abonado!.abono.nombre.capitalize(),
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Número de ID",
                    style: robotoLabelSmallStyle(
                      context,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.numDocumento,
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Emitido el y Expira en
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Emitido el",
                    style: robotoLabelSmallStyle(
                      context,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subscriptionReadableDate(abonado!.abono.dateStartSuscriber),
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Expira en",
                    style: robotoLabelSmallStyle(
                      context,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subscriptionReadableDate(abonado!.abono.dateEndSuscriber),
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),

          // QR Code con fondo blanco
          Container(
            width: size.height * 0.18,
            height: size.height * 0.18,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: PrettyQrView.data(
              data: user.numDocumento,
              decoration: const PrettyQrDecoration(
                shape: PrettyQrSmoothSymbol(color: Colors.black),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Número de identificación
          Text(
            "#${user.numDocumento}",
            style: robotoTitleSmallStyle(
              context,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Row _cardHeader(String? commercialName) => Row(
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
              'assets/images/${Global.clubKey}/team_logo.png', // Cambia la ruta según tu imagen
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            commercialName ?? "",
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
                      imgAsset: 'assets/images/${Global.clubKey}/team_logo.png',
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
