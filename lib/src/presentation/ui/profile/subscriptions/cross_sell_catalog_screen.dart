import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/helpers/money_cents.dart';
import 'package:fan_app_base/src/domain/models/cross_sell_product.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/product_detail_screen.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/subscription_billing_data_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';

class CrossSellCatalogScreen extends StatefulWidget {
  const CrossSellCatalogScreen({
    super.key,
    required this.subscription,
    required this.subscriptionCart,
  });

  final Subscription subscription;
  final SubscriptionCart subscriptionCart;

  @override
  State<CrossSellCatalogScreen> createState() => _CrossSellCatalogScreenState();
}

class _CrossSellCatalogScreenState extends State<CrossSellCatalogScreen> {
  // Carrito de productos cross-sell
  final CrossSellCart _crossSellCart = CrossSellCart();

  @override
  Widget build(BuildContext context) {
    final crossSellCatalogs = widget.subscription.crossSellCatalogs;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        centerTitle: false,
        title: Text('Merch oficial', style: robotoTitleLargeStyle(context)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: GlobalWidgets.pagePadding(),
              child: Column(
                children: [
                  // Lista horizontal de productos
                  if (crossSellCatalogs.isNotEmpty)
                    SizedBox(
                      height: 280,
                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 8),
                        scrollDirection: Axis.horizontal,
                        itemCount: crossSellCatalogs
                            .expand((catalog) => catalog.products)
                            .length,
                        itemBuilder: (context, index) {
                          final product = crossSellCatalogs
                              .expand((catalog) => catalog.products)
                              .elementAt(index);
                          return _buildProductCard(context, product);
                        },
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Detalle de la compra (resumen)
                  _buildPurchaseDetail(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Botón "Ir a pagar"
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _goToCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
              ),
              label: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Ir a pagar',
                  style: robotoStyle(500, 16, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final isAdded = _crossSellCart.products.any(
      (p) => p.productId == product.id,
    );
    final size = MediaQuery.sizeOf(context);
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      width: size.width * 0.45,

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen del producto
          Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: hexOrRGBToColor('#757780')),
            ),
            child: product.images.isEmpty
                ? Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: hexOrRGBToColor('#757780'),
                      size: 40,
                    ),
                  )
                : ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                    child: PredefinedImage(
                      imgUrl: product.images.first,
                      imgId: product.id,
                      imgAsset: 'assets/images/${Global.clubKey}/team_logo.png',
                    ),
                  ),
          ),

          // Información del producto
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Text(
                product.name,
                style: robotoLabelLargeStyle(
                  context,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _getPriceText(product),
                style: robotoTitleSmallStyle(
                  context,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),

              // Botón Agregar o Editar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handleProductAction(product),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAdded ? Icons.edit : Icons.add,
                        color: AppTheme.lightModeBlack,
                        size: 16,
                      ),
                      if (!isAdded) ...[
                        const SizedBox(width: 4),
                        Text(
                          'Agregar',
                          style: robotoTitleSmallStyle(
                            context,
                            color: AppTheme.lightModeBlack,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseDetail() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: hexOrRGBToColor('#EEEDF4'),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con expand/collapse
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Detalle de la compra', style: robotoStyle(600, 16)),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 24,
                color: Colors.black,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Lista de abonos
          ...widget.subscriptionCart.individualSubscriptions.map(
            (subscription) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '1 ${subscription.categoria}',
                      style: robotoStyle(400, 14),
                    ),
                  ),
                  Text(
                    '\$${subscription.precio.toStringAsFixed(2)}',
                    style: robotoStyle(500, 14),
                  ),
                ],
              ),
            ),
          ),

          // Lista de productos agregados
          ..._crossSellCart.products.map((product) {
            // Construir el texto del producto
            final productText =
                product.variantInfo != null && product.variantInfo!.isNotEmpty
                ? '${product.quantity} ${product.name} ${product.variantInfo}'
                : '${product.quantity} ${product.name}';

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(productText, style: robotoStyle(400, 14)),
                  ),
                  Text(
                    '\$${product.subtotal.toStringAsFixed(2)}',
                    style: robotoStyle(500, 14),
                  ),
                ],
              ),
            );
          }),

          const Divider(height: 24),

          // Subtotal
          _buildDetailRow('Subtotal', _calculateSubtotal()),

          // IVA 15%
          _buildDetailRow('Iva 15%', _calculateIVA()),

          const SizedBox(height: 8),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: robotoStyle(700, 18)),
              Text(
                '\$${_calculateTotal().toStringAsFixed(2)}',
                style: robotoStyle(700, 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: robotoStyle(400, 14)),
          Text('\$${amount.toStringAsFixed(2)}', style: robotoStyle(400, 14)),
        ],
      ),
    );
  }

  int _calculateSubtotalCents() {
    // Suma de abonos en centavos
    final subscriptionsCents = widget.subscriptionCart.totalPriceCents;
    // Suma de productos en centavos
    final productsCents = _crossSellCart.totalCents;
    return subscriptionsCents + productsCents;
  }

  double _calculateSubtotal() => doubleFromCents(_calculateSubtotalCents());

  int _calculateIVACents() {
    return vatCentsOnTotal(
      subtotalCents: _calculateSubtotalCents(),
      vatBps: 1500,
    );
  }

  double _calculateIVA() => doubleFromCents(_calculateIVACents());

  int _calculateTotalCents() {
    return _calculateSubtotalCents() + _calculateIVACents();
  }

  double _calculateTotal() => doubleFromCents(_calculateTotalCents());

  Future<void> _handleProductAction(Product product) async {
    // Buscar el producto actual en el carrito
    final currentProduct = _crossSellCart.products
        .where((p) => p.productId == product.id)
        .toList();

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          product: product,
          initialSelections: currentProduct.isNotEmpty
              ? {
                  'product_id': currentProduct.first.productId,
                  'name': currentProduct.first.name,
                  'price': currentProduct.first.price,
                  'quantity': currentProduct.first.quantity,
                  'variant': currentProduct.first.variantInfo,
                  'variant_id': currentProduct.first.variantId,
                }
              : null,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        final quantity = result['quantity'] as int;
        if (quantity > 0) {
          // Primero eliminar productos existentes de este productId
          _crossSellCart.removeProduct(product.id);

          // Agregar el nuevo producto
          final variantId = result['variant_id'] as String?;
          final variantInfo = result['variant'] as String?;
          final priceCents =
              result['price_cents'] as int? ??
              centsFromDynamic(result['price']);

          final crossSellProduct = variantId != null
              ? CrossSellProduct.withVariant(
                  productId: product.id,
                  name: product.name,
                  priceCents: priceCents,
                  quantity: quantity,
                  variantId: variantId,
                  variantInfo: variantInfo ?? '',
                )
              : CrossSellProduct.simple(
                  productId: product.id,
                  name: product.name,
                  priceCents: priceCents,
                  quantity: quantity,
                );

          _crossSellCart.addOrUpdateProduct(crossSellProduct);
        } else {
          // Remover el producto si la cantidad es 0
          _crossSellCart.removeProduct(product.id);
        }
      });
    }
  }

  void _goToCheckout() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    // Navegar a la pantalla de datos de facturación
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SubscriptionBillingDataScreen(
          subscriptionCart: widget.subscriptionCart,
          subscription: widget.subscription,
          crossSellProducts: _crossSellCart,
        ),
      ),
    );
  }

  String _getPriceText(Product product) {
    return product.price.toStringAsFixed(2);
    // Si el producto no tiene variantes, usar el precio base
    // if (product.variants.isEmpty) {
    //   return '\$${product.price.toStringAsFixed(2)}';
    // }

    // // Calcular el precio mínimo y máximo de las variantes
    // final prices = product.variants.map((v) => v.price).toList();
    // final minPrice = prices.reduce((a, b) => a < b ? a : b);
    // final maxPrice = prices.reduce((a, b) => a > b ? a : b);

    // // Si todos los precios son iguales, mostrar solo el precio
    // if (minPrice == maxPrice) {
    //   return '\$${minPrice.toStringAsFixed(2)}';
    // }

    // // Si hay variación de precios, mostrar "Desde..."
    // return 'Desde \$${minPrice.toStringAsFixed(2)}';
  }
}
