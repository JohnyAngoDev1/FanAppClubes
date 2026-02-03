import 'package:fan_app_base/helpers/money_cents.dart';

/// Representa un producto cross-sell en el carrito de compra
class CrossSellProduct {
  final String productId;
  final String name;
  final int priceCents;
  final int quantity;
  final String? variantId;
  final String? variantInfo; // ej: "Talla M - Azul"

  /// Precio unitario en double SOLO para UI. Para cálculos usa [priceCents].
  double get price => doubleFromCents(priceCents);

  /// Subtotal en centavos
  int get subtotalCents => priceCents * quantity;

  /// Subtotal en double SOLO para UI.
  double get subtotal => doubleFromCents(subtotalCents);

  CrossSellProduct({
    required this.productId,
    required this.name,
    required this.priceCents,
    required this.quantity,
    this.variantId,
    this.variantInfo,
  });

  /// Crea un producto simple (sin variantes)
  factory CrossSellProduct.simple({
    required String productId,
    required String name,
    required int priceCents,
    required int quantity,
  }) {
    return CrossSellProduct(
      productId: productId,
      name: name,
      priceCents: priceCents,
      quantity: quantity,
    );
  }

  /// Crea un producto con variante
  factory CrossSellProduct.withVariant({
    required String productId,
    required String name,
    required int priceCents,
    required int quantity,
    required String variantId,
    required String variantInfo,
  }) {
    return CrossSellProduct(
      productId: productId,
      name: name,
      priceCents: priceCents,
      quantity: quantity,
      variantId: variantId,
      variantInfo: variantInfo,
    );
  }

  /// Copia con modificación de cantidad
  CrossSellProduct copyWith({int? quantity}) {
    return CrossSellProduct(
      productId: productId,
      name: name,
      priceCents: priceCents,
      quantity: quantity ?? this.quantity,
      variantId: variantId,
      variantInfo: variantInfo,
    );
  }

  /// Serialización
  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'name': name,
      'price_cents': priceCents,
      'price': decimalStringFromCents(priceCents),
      'quantity': quantity,
      'variant_id': variantId,
      'variant_info': variantInfo,
    };
  }

  /// Deserialización
  factory CrossSellProduct.fromJson(Map<String, dynamic> json) {
    return CrossSellProduct(
      productId: json['product_id'] as String,
      name: json['name'] as String,
      priceCents:
          json['price_cents'] as int? ?? centsFromDynamic(json['price']),
      quantity: json['quantity'] as int,
      variantId: json['variant_id'] as String?,
      variantInfo: json['variant_info'] as String?,
    );
  }

  @override
  String toString() {
    final variantStr = variantInfo != null ? ' ($variantInfo)' : '';
    return '$quantity x $name$variantStr - ${decimalStringFromCents(priceCents)} cada uno';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CrossSellProduct &&
        other.productId == productId &&
        other.variantId == variantId;
  }

  @override
  int get hashCode => Object.hash(productId, variantId);
}

/// Contenedor para manejar múltiples productos cross-sell
class CrossSellCart {
  final List<CrossSellProduct> products;

  CrossSellCart({List<CrossSellProduct>? products}) : products = products ?? [];

  /// Total en centavos de todos los productos
  int get totalCents {
    return products.fold<int>(0, (sum, product) => sum + product.subtotalCents);
  }

  /// Total en double SOLO para UI.
  double get total => doubleFromCents(totalCents);

  /// Cantidad total de productos
  int get totalQuantity {
    return products.fold<int>(0, (sum, product) => sum + product.quantity);
  }

  /// Verifica si el carrito está vacío
  bool get isEmpty => products.isEmpty;

  /// Verifica si el carrito tiene productos
  bool get isNotEmpty => products.isNotEmpty;

  /// Agrega o actualiza un producto
  void addOrUpdateProduct(CrossSellProduct product) {
    final index = products.indexWhere(
      (p) =>
          p.productId == product.productId && p.variantId == product.variantId,
    );

    if (index >= 0) {
      // Actualizar cantidad del producto existente
      final existing = products[index];
      products[index] = existing.copyWith(
        quantity: existing.quantity + product.quantity,
      );
    } else {
      // Agregar nuevo producto
      products.add(product);
    }
  }

  /// Elimina un producto
  void removeProduct(String productId, {String? variantId}) {
    products.removeWhere(
      (p) => p.productId == productId && p.variantId == variantId,
    );
  }

  /// Actualiza la cantidad de un producto
  void updateQuantity(String productId, int quantity, {String? variantId}) {
    final index = products.indexWhere(
      (p) => p.productId == productId && p.variantId == variantId,
    );

    if (index >= 0) {
      if (quantity <= 0) {
        products.removeAt(index);
      } else {
        products[index] = products[index].copyWith(quantity: quantity);
      }
    }
  }

  /// Limpia el carrito
  void clear() {
    products.clear();
  }

  /// Serialización
  Map<String, dynamic> toJson() {
    return {
      'products': products.map((p) => p.toJson()).toList(),
      'total_cents': totalCents,
      'total': decimalStringFromCents(totalCents),
    };
  }

  /// Deserialización
  factory CrossSellCart.fromJson(Map<String, dynamic> json) {
    return CrossSellCart(
      products: (json['products'] as List?)
          ?.map((p) => CrossSellProduct.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Copia
  CrossSellCart copyWith({List<CrossSellProduct>? products}) {
    return CrossSellCart(products: products ?? List.from(this.products));
  }
}
