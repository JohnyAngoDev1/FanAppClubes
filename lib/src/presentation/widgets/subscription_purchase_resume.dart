import 'package:fan_app_base/extensions/string_extensions.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/money_utils.dart';
import 'package:flutter/material.dart';

class SubscriptionPurchaseResume extends StatefulWidget {
  const SubscriptionPurchaseResume({
    super.key,
    required this.subscriptionLocality,
    required this.subscriptionCart,
    this.onDiscountCodeTap,
    this.initiallyExpanded = false,
  });

  final SubscriptionCart subscriptionCart;
  final String subscriptionLocality;
  final VoidCallback? onDiscountCodeTap;
  final bool initiallyExpanded;

  @override
  State<SubscriptionPurchaseResume> createState() =>
      _SubscriptionPurchaseResumeState();
}

class _SubscriptionPurchaseResumeState
    extends State<SubscriptionPurchaseResume> {
  bool isExpanded = false;
  double codeAppliedDiscount = 0.0;

  SubscriptionCart get cart => widget.subscriptionCart;
  VoidCallback? get onDiscountCodeTap => widget.onDiscountCodeTap;

  double get subtotal => cart.totalPrice;
  double get iva => subtotal * 0.15; // 15% IVA
  double get total => subtotal + iva - codeAppliedDiscount;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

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
      initiallyExpanded: widget.initiallyExpanded,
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
                      //   if (ticket.discountCode == null &&
                      //       onDiscountCodeTap != null)
                      //     Padding(
                      //       padding: const EdgeInsets.symmetric(vertical: 8.0),
                      //       child: Column(
                      //         children: [
                      //           InkWell(
                      //             onTap: onDiscountCodeTap,
                      //             child: Row(
                      //               mainAxisAlignment: MainAxisAlignment.center,
                      //               children: [
                      //                 Icon(
                      //                   Icons.local_activity,
                      //                   color: AppTheme.lightModeBlueEmphasis,
                      //                 ),
                      //                 const SizedBox(width: 8),
                      //                 Text(
                      //                   'Añadir código de descuento',
                      //                   style: robotoStyle(
                      //                     500,
                      //                     14,
                      //                     color: AppTheme.lightModeBlueEmphasis,
                      //                     decoration: TextDecoration.underline,
                      //                   ),
                      //                 ),
                      //               ],
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //     ),
                    ],
                  ),
                )
              : const SizedBox(),
        ],
      ),
      children: [
        // Lista de suscripciones individuales separadas
        ...cart.individualSubscriptions.map((subscription) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '1 ${widget.subscriptionLocality} ${subscription.categoria.contains('Tercera') ? 'Tercera edad y personas con discapacidad' : subscription.categoria} - ${subscription.hasSubscriberInfo ? '${subscription.subscriberName!.capitalize()} ${subscription.subscriberLastName!.capitalize()}' : 'Sin asignar'}',
                    style: robotoLabelMediumStyle(
                      context,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: size.width * 0.18,
                  child: Text(
                    textAlign: TextAlign.end,
                    MoneyUtils.formatCurrency(subscription.precio),
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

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
      ],
    );
  }
}
