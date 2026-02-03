import 'package:fan_app_base/extensions/string_extensions.dart';
import 'package:fan_app_base/helpers/money_cents.dart';
import 'package:fan_app_base/src/domain/models/cross_sell_product.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/money_utils.dart';
import 'package:flutter/material.dart';

class SubscriptionPurchaseResume extends StatefulWidget {
  const SubscriptionPurchaseResume({
    super.key,
    required this.subscriptionLocality,
    required this.subscriptionCart,
    this.subscription,
    this.crossSellProducts,
    this.onDiscountCodeTap,
    this.initiallyExpanded = false,
    this.discountCode,
  });

  final SubscriptionCart subscriptionCart;
  final String subscriptionLocality;
  final Subscription? subscription;
  final CrossSellCart? crossSellProducts;
  final VoidCallback? onDiscountCodeTap;
  final bool initiallyExpanded;
  final DiscountCode? discountCode;

  @override
  State<SubscriptionPurchaseResume> createState() =>
      _SubscriptionPurchaseResumeState();
}

class _SubscriptionPurchaseResumeState
    extends State<SubscriptionPurchaseResume> {
  bool isExpanded = false;

  SubscriptionCart get cart => widget.subscriptionCart;
  VoidCallback? get onDiscountCodeTap => widget.onDiscountCodeTap;
  Subscription? get subscription => widget.subscription;
  CrossSellCart? get crossSellProducts => widget.crossSellProducts;
  DiscountCode? get discountCode => widget.discountCode;

  int get _productsTotalCents {
    if (crossSellProducts == null || crossSellProducts!.isEmpty) return 0;
    return crossSellProducts!.totalCents;
  }

  int get subtotalCents => cart.totalPriceCents + _productsTotalCents;

  double get subtotal => doubleFromCents(subtotalCents);

  int get codeDiscountCents {
    if (discountCode == null) return 0;
    final discountBps = (discountCode!.descuento * 100)
        .toInt(); // 15% -> 1500 bps
    final discountCents =
        ((subtotalCents * discountBps) + 5000) ~/ 10000; // half-up
    return discountCents;
  }

  double get codeDiscount => doubleFromCents(codeDiscountCents);

  int get subtotalAfterDiscountCents => subtotalCents - codeDiscountCents;

  double get subtotalAfterDiscount =>
      doubleFromCents(subtotalAfterDiscountCents);

  int get ivaCents {
    // IVA 15% = 1500 basis points
    return vatCentsOnTotal(
      subtotalCents: subtotalAfterDiscountCents,
      vatBps: 1500,
    );
  }

  double get iva => doubleFromCents(ivaCents);

  int get totalCents => subtotalAfterDiscountCents + ivaCents;

  double get total => doubleFromCents(totalCents);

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
                      if (discountCode == null && onDiscountCodeTap != null)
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
                      if (discountCode != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppTheme.lightModeSuccessGreen,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Código "${discountCode!.codigo}" aplicado',
                                style: robotoStyle(
                                  500,
                                  14,
                                  color: AppTheme.lightModeSuccessGreen,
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

        // Lista de productos cross-sell
        if (crossSellProducts != null && crossSellProducts!.isNotEmpty)
          ...crossSellProducts!.products.map((product) {
            // Construir el texto del producto
            final productText =
                product.variantInfo != null && product.variantInfo!.isNotEmpty
                ? '${product.quantity} ${product.name} (${product.variantInfo})'
                : '${product.quantity} ${product.name}';

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      productText,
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
                      MoneyUtils.formatCurrency(product.subtotal),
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

        // Mostrar descuento por código si existe
        if (discountCode != null) ...[
          Row(
            children: [
              SizedBox(
                width: size.width * 0.45,
                child: Text(
                  'Descuento (${discountCode!.descuento.toStringAsFixed(0)}%)',
                  style: robotoStyle(
                    400,
                    14,
                    color: AppTheme.lightModeSuccessGreen,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  textAlign: TextAlign.end,
                  '- ${MoneyUtils.formatCurrency(codeDiscount)}',
                  style: robotoStyle(
                    600,
                    14,
                    color: AppTheme.lightModeSuccessGreen,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              SizedBox(
                width: size.width * 0.45,
                child: Text(
                  'Subtotal con descuento',
                  style: robotoStyle(400, 14),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  textAlign: TextAlign.end,
                  MoneyUtils.formatCurrency(subtotalAfterDiscount),
                  style: robotoStyle(600, 14),
                ),
              ),
            ],
          ),
        ],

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
