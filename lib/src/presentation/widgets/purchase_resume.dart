import 'package:fan_app_base/extensions/double_extensions.dart';
import 'package:fan_app_base/utils/money_utils.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PurchaseResume extends StatefulWidget {
  const PurchaseResume({
    super.key,
    required this.ticket,
    this.onDiscountCodeTap,
  });

  final TicketEntry ticket;
  final VoidCallback? onDiscountCodeTap;

  @override
  State<PurchaseResume> createState() => _PurchaseResumeState();
}

class _PurchaseResumeState extends State<PurchaseResume> {
  int membershipDiscountPercentage = 0;
  String typeSubscriber = '';
  double total = 0.0;
  double iva = 0.0;
  double impuestoMunicipal = 0.0;
  double subtotal = 0.0;
  double membershipDiscount = 0.0;
  double codeAppliedDiscount = 0.0;
  bool isExpanded = true;

  @override
  void initState() {
    SharedPreferences.getInstance().then((prefs) {
      membershipDiscountPercentage = prefs.getInt('descuento_abonado') ?? 0;
      typeSubscriber = prefs.getString('type_subscriber') ?? '';
      setState(() {});
    });

    super.initState();
  }

  TicketEntry get ticket => widget.ticket;
  VoidCallback? get onDiscountCodeTap => widget.onDiscountCodeTap;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    membershipDiscount = _getMembershipDiscount(ticket);
    codeAppliedDiscount = _getCodeAppliedDiscount(ticket);
    subtotal = _getSubtotal() - membershipDiscount - codeAppliedDiscount;
    iva = (subtotal * 0.15).toMoney();
    impuestoMunicipal = (subtotal * 0.05).toMoney();
    total = subtotal + iva + impuestoMunicipal;

    return ExpansionTile(
      backgroundColor: AppTheme.cardsBackground,
      collapsedBackgroundColor: AppTheme.cardsBackground,
      // tilePadding: const EdgeInsets.symmetric(horizontal: 24),
      tilePadding: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.transparent, width: 1),
      ),
      childrenPadding: const EdgeInsets.all(24),
      initiallyExpanded: true,
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      showTrailingIcon: false,
      onExpansionChanged: (expanded) {
        setState(() {
          isExpanded = expanded;
        });
      },
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Row(
          children: [
            Text('Detalle de la compra', style: robotoStyle(500, 16)),
            const Spacer(),
            const Icon(Icons.arrow_drop_down_outlined),
          ],
        ),
      ),
      subtitle: Column(
        children: [
          Divider(thickness: 0.3, height: 3),
          !isExpanded
              ? Padding(
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: size.width * 0.45,
                            child: Text('Total', style: robotoStyle(700, 22)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              textAlign: TextAlign.end,
                              MoneyUtils.formatCurrency(total),
                              style: robotoStyle(700, 22),
                            ),
                          ),
                        ],
                      ),
                      if (ticket.discountCode == null &&
                          onDiscountCodeTap != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            children: [
                              InkWell(
                                onTap: onDiscountCodeTap,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.local_activity,
                                      color: AppTheme.lightModeBlueEmphasis,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Añadir código de descuento',
                                      style: robotoStyle(
                                        500,
                                        14,
                                        color: AppTheme.lightModeBlueEmphasis,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                )
              : const SizedBox(),
        ],
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Entradas',
            style: robotoStyle(500, 12, color: AppTheme.lightModeBlack),
          ),
        ),
        const SizedBox(height: 5),
        ...ticket.areas.map((area) {
          return Column(
            children: [
              ...area.attendees.map((attendee) {
                return Row(
                  children: [
                    Expanded(
                      child: Text(
                        '1 ${area.area} - ${attendee.type}',
                        style: robotoStyle(400, 14),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: size.width * 0.18,
                      child: Text(
                        textAlign: TextAlign.end,
                        MoneyUtils.formatCurrency(attendee.finalPrice),
                        style: robotoStyle(
                          700,
                          14,
                          color: AppTheme.lightModeBlack,
                          // color:
                          //     attendee.aplicaDescuentoPorMembresia
                          //         ? AppTheme.lightModeBlueEmphasis
                          //         : AppTheme.lightModeBlack,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          );
        }),

        if (membershipDiscount + codeAppliedDiscount > 0)
          Column(
            children: [
              Divider(thickness: 0.3),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Descuentos',
                  style: robotoStyle(500, 12, color: AppTheme.lightModeBlack),
                ),
              ),
              const SizedBox(height: 5),
              membershipDiscount != 0
                  ? Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Abonado - $typeSubscriber ($membershipDiscountPercentage% desc.)',
                                style: robotoStyle(400, 14),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: size.width * 0.18,
                              child: Text(
                                textAlign: TextAlign.end,
                                "- ${MoneyUtils.formatCurrency(membershipDiscount)}",
                                style: robotoStyle(700, 14),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox(),
              codeAppliedDiscount != 0
                  ? Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Código dto. - (${ticket.discountCode!.codigo})',
                                style: robotoStyle(400, 14),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: size.width * 0.18,
                              child: Text(
                                textAlign: TextAlign.end,
                                "- ${MoneyUtils.formatCurrency(codeAppliedDiscount)}",
                                style: robotoStyle(700, 14),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox(),
            ],
          ),

        Divider(thickness: 0.3, height: 10),
        const SizedBox(height: 10),
        Row(
          children: [
            SizedBox(
              width: size.width * 0.45,
              child: Text('Subtotal', style: robotoStyle(400, 14)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                textAlign: TextAlign.end,
                MoneyUtils.formatCurrency(subtotal),
                style: robotoStyle(600, 14),
              ),
            ),
          ],
        ),

        Row(
          children: [
            SizedBox(
              width: size.width * 0.45,
              child: Text('IVA 15%', style: robotoStyle(400, 14)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                textAlign: TextAlign.end,
                MoneyUtils.formatCurrency(iva),
                style: robotoStyle(600, 14),
              ),
            ),
          ],
        ),
        Row(
          children: [
            SizedBox(
              width: size.width * 0.45,
              child: Text('Impuesto Municipal 5%', style: robotoStyle(400, 14)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                textAlign: TextAlign.end,
                MoneyUtils.formatCurrency(impuestoMunicipal),
                style: robotoStyle(600, 14),
              ),
            ),
          ],
        ),

        Divider(thickness: 0.3),

        Row(
          children: [
            SizedBox(
              width: size.width * 0.45,
              child: Text('Total', style: robotoStyle(700, 22)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                textAlign: TextAlign.end,
                MoneyUtils.formatCurrency(total),
                style: robotoStyle(700, 22),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (ticket.discountCode == null && onDiscountCodeTap != null)
          Column(
            children: [
              InkWell(
                onTap: onDiscountCodeTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.local_activity,
                      color: AppTheme.lightModeBlueEmphasis,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Añadir código de descuento',
                      style: robotoStyle(
                        500,
                        14,
                        color: AppTheme.lightModeBlueEmphasis,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  double _getMembershipDiscount(TicketEntry ticket) {
    double discount = 0;
    for (final area in ticket.areas) {
      for (final attendee in area.attendees) {
        if (attendee.aplicaDescuentoPorMembresia) {
          discount +=
              (attendee.finalPrice *
              (membershipDiscountPercentage / 100).toMoney());
        }
      }
    }
    return discount;
  }

  double _getSubtotal() {
    double subtotal = 0;
    for (final area in ticket.areas) {
      for (final attendee in area.attendees) {
        subtotal += attendee.finalPrice;
      }
    }
    return subtotal;
  }

  static double _getCodeAppliedDiscount(TicketEntry ticket) {
    if (ticket.discountCode != null) {
      return ticket.discountCode!.descuento;
    }
    return 0.0;
  }
}
