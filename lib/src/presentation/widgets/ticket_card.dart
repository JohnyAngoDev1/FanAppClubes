import 'dart:typed_data';
import 'package:fan_app_base/extensions/double_extensions.dart';
import 'package:fan_app_base/extensions/string_extensions.dart';
import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/services/share_service.dart';
import 'package:fan_app_base/src/domain/models/match.dart' as mtc;
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/providers/configs/configs_provider.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/global_navigator.dart';
import 'package:fan_app_base/utils/responsive.dart';
import 'package:fan_app_base/utils/ticket_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:screenshot/screenshot.dart';

class TicketCard extends ConsumerWidget {
  TicketCard({
    super.key,
    required this.ticket,
    required this.attendee,
    required this.area,
    required this.isAbonado,
    required this.isChild,
    required this.ticketNumber,
  });

  final TicketEntry ticket;
  final Attendee attendee;
  final Area area;
  final bool isAbonado;
  final bool isChild;
  final int ticketNumber;
  // Removed pixelRatio as a field since it is now a local variable in the build method.

  //Create an instance of ScreenshotController
  final ScreenshotController screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.sizeOf(context);
    final responsive = Responsive(context);
    final mtc.Match match = ticket.match;
    final billingData = ticket.billingData;
    final user = ticket.user;
    final abonado = ticket.abonado;
    final socialReason = ref.watch(companySocialReasonProvider);

    String fullName = "";
    String dni = "";

    if (abonado != null) {
      fullName = billingData.fullName;
      dni = billingData.dni;
    } else if (user != null && user is Map) {
      fullName = '${user['nombres']} ${user['apellidos']}';
      dni = user['num_documento'] ?? '';
    } else {
      fullName = billingData.fullName;
      dni = billingData.dni;
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Stack(
        children: [
          Screenshot(
            controller: screenshotController,
            child: Container(
              height: size.height * 0.85,
              width: size.width * 0.9,
              decoration: BoxDecoration(
                color: AppTheme.cardsBackground,
                image: const DecorationImage(
                  opacity: 0.08,
                  image: AssetImage('assets/images/ticket_background.png'),
                  fit: BoxFit.fill,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.7),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  FittedBox(
                    child: Text(
                      match.venueTitle,
                      style: robotoTitleSmallStyle(
                        context,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: responsive.wPercent(30),
                        child: Column(
                          children: [
                            SizedBox(
                              width: responsive.wPercent(13),
                              height: responsive.wPercent(13),
                              child: PredefinedImage(
                                key: ValueKey(match.homeTeam.logo),
                                imgUrl: match.homeTeam.logo,
                                imgId: match.homeTeam.name,
                                circular: true,
                                imgAsset: "assets/images/custom_team_logo.png",
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              match.homeTeam.name,
                              textAlign: TextAlign.center,
                              style: robotoLabelMediumStyle(
                                context,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(
                        width: responsive.wPercent(30),
                        child: Column(
                          children: [
                            SizedBox(
                              width: responsive.wPercent(13),
                              height: responsive.wPercent(13),
                              child: PredefinedImage(
                                key: ValueKey(match.awayTeam.logo),
                                imgUrl: match.awayTeam.logo,
                                imgId: match.awayTeam.name,
                                circular: true,
                                imgAsset: "assets/images/custom_team_logo.png",
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              match.awayTeam.name,
                              textAlign: TextAlign.center,
                              style: robotoLabelMediumStyle(
                                context,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Divider(thickness: 0.3),
                  Column(
                    children: [
                      Text(
                        "${match.venueCity} - ${match.venueName}",
                        style: robotoLabelMediumStyle(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${fixedDateTimeMin(match.date, separator: " ")} | ${match.hour != null ? fixedTimeMinFromTimeOfDay(match.hour) : "Hora por confirmar"}",
                        style: robotoLabelLargeStyle(
                          context,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  Divider(thickness: 0.3),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Localidad',
                              style: robotoLabelLargeStyle(context),
                              maxLines: 1,
                            ),
                            Text(
                              area.area,
                              style: robotoLabelLargeStyle(
                                context,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('Fila', style: robotoLabelLargeStyle(context)),
                            Text(
                              attendee.row,
                              style: robotoLabelLargeStyle(
                                context,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Asiento',
                              style: robotoLabelLargeStyle(context),
                            ),
                            Text(
                              "${attendee.seat}",
                              style: robotoLabelLargeStyle(
                                context,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Divider(thickness: 0.3),
                  Column(
                    children: [
                      Text(
                        "${fullName.capitalizeAll()} (${attendee.type})",
                        style: robotoLabelLargeStyle(
                          context,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                      ),
                      Text(dni, style: robotoLabelMediumStyle(context)),
                    ],
                  ),

                  isAbonado
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 4),
                            Container(
                              width: size.width * 0.4,
                              height: 25,
                              decoration: BoxDecoration(
                                color: hexOrRGBToColor("#FFE08D"),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.stars, size: 15),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: FittedBox(
                                      child: Text(
                                        isChild
                                            ? "Abonado Menor de Edad"
                                            : "Abonado Principal",
                                        style: robotoLabelMediumStyle(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : const SizedBox(),
                  const SizedBox(height: 10),
                  Container(
                    height: size.height * 0.15,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.7),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: PrettyQrView.data(
                      data: attendee.ticketCode!,
                      // decoration: const PrettyQrDecoration(
                      //   image: PrettyQrDecorationImage(
                      //     image: AssetImage('assets/images/${Global.clubKey}/team_logo.png'),
                      //   ),
                      // ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "#$ticketNumber",
                    style: robotoTitleSmallStyle(
                      context,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  if (!isAbonado)
                    Column(
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "Impuesto Mun. 5%: ${(TicketUtils.calculateAttendeeFinalPrice(attendee, ticket) * 0.05).toMoney()}",
                                    textAlign: TextAlign.end,
                                    style: robotoLabelSmallStyle(
                                      context,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                  Text(
                                    "Iva 15%: ${(TicketUtils.calculateAttendeeFinalPrice(attendee, ticket) * 0.15).toMoney()}",
                                    textAlign: TextAlign.end,
                                    style: robotoLabelSmallStyle(
                                      context,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "PVP Total: \$ ${(TicketUtils.calculateAttendeeFinalPrice(attendee, ticket) + (TicketUtils.calculateAttendeeFinalPrice(attendee, ticket) * 0.20)).toMoney()}",
                                style: robotoLabelLargeStyle(
                                  context,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Este ticket electrónico es personal, una vez escaneado en la puerta será bloqueado. En caso de mal uso e intento de reingreso el club se reserva el derecho de admisión y presentar los cargos por intento de estafa a las autoridades competentes',
                    textAlign: TextAlign.center,
                    style: robotoLabelSmallStyle(
                      context,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aut. Emisión: ${ticket.match.authEmision}',
                    style: robotoLabelSmallStyle(
                      context,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Aut. Aforo: ${ticket.match.authAforo}',
                    style: robotoLabelSmallStyle(
                      context,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$socialReason.\nR.U.C.: ${Global.clubRuc}',
                    textAlign: TextAlign.center,
                    style: robotoLabelSmallStyle(
                      context,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          !isAbonado
              ? Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      SizedBox(
                        width: size.width * 0.5,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: hexOrRGBToColor("#DFE1F9"),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () =>
                              _shareTicket(context, attendee.ticketCode!),
                          icon: Icon(Icons.share),
                          label: Text(
                            "Compartir ticket",
                            style: robotoStyle(500, 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox(),
        ],
      ),
    );
  }

  Future<void> _shareTicket(BuildContext context, String ticketId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      final Uint8List? capturedImage = await screenshotController.capture(
        pixelRatio: 2.0,
      );

      if (capturedImage == null) {
        throw Exception("No se pudo capturar la imagen del ticket.");
      }

      if (context.mounted) {
        await ShareService.shareImage(
          capturedImage,
          ticketId,
          fileName: 'ticket_$ticketId',
          context: context,
        );
      }
    } catch (e) {
      GlobalNavigator.showBasicAlert("Fan App", e.toString(), "Ok");
    }
  }
}
