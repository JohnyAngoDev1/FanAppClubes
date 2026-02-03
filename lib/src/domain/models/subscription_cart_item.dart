import 'subscription.dart';
import 'package:fan_app_base/helpers/money_cents.dart';

/// Resultado de validación para operaciones del carrito
class ValidationResult {
  final bool isValid;
  final String message;

  ValidationResult({required this.isValid, this.message = ''});
}

/// Representa un ítem en el carrito con cantidad por categoría
class SubscriptionCartItem {
  final String categoriaId;
  final String categoria;
  final int precioCents;

  /// Precio en double SOLO para UI. Para cálculos usa [precioCents].
  double get precio => doubleFromCents(precioCents);
  final String? rangoEdad;
  final bool mainCategory;
  int cantidad;

  SubscriptionCartItem({
    required this.categoriaId,
    required this.categoria,
    required this.precioCents,
    this.rangoEdad,
    required this.mainCategory,
    this.cantidad = 0,
  });

  factory SubscriptionCartItem.fromPrecioCategoria(
    PrecioCategoria precioCategoria,
  ) {
    return SubscriptionCartItem(
      categoriaId: precioCategoria.id,
      categoria: precioCategoria.category,
      precioCents: precioCategoria.priceCents,
      rangoEdad: precioCategoria.ageRange,
      mainCategory: precioCategoria.mainCategory,
    );
  }

  int get subtotalCents => precioCents * cantidad;

  /// Subtotal en double SOLO para UI.
  double get subtotal => doubleFromCents(subtotalCents);

  Map<String, dynamic> toJson() {
    return {
      'categoriaId': categoriaId,
      'categoria': categoria,
      'precio_cents': precioCents,
      'precio': decimalStringFromCents(precioCents),
      'rangoEdad': rangoEdad,
      'mainCategory': mainCategory,
      'cantidad': cantidad,
    };
  }
}

/// Representa una suscripción individual con información completa del suscriptor
class SubscriptionIndividual {
  final String id; // ID único para cada suscripción individual
  final String categoriaId;
  final String categoria;
  final int precioCents;

  /// Precio en double SOLO para UI. Para cálculos usa [precioCents].
  double get precio => doubleFromCents(precioCents);
  final String mainId;
  final String logic;
  final String subscriptionId;

  // Información del abonado/subscriptor
  String? subscriberName;
  String? subscriberLastName;
  String? subscriberDocumentType;
  String? subscriberDocumentId;
  String? subscriberCellphone;
  String? subscriberEmail;
  bool? isMainSubscriber;
  bool? isChildSubscriber;

  SubscriptionIndividual({
    required this.id,
    required this.categoriaId,
    required this.categoria,
    required this.precioCents,
    required this.mainId,
    required this.subscriptionId,
    this.logic = 'i',
    this.subscriberName,
    this.subscriberLastName,
    this.subscriberDocumentType,
    this.subscriberDocumentId,
    this.subscriberCellphone,
    this.subscriberEmail,
    this.isMainSubscriber,
    this.isChildSubscriber,
  });

  factory SubscriptionIndividual.fromPrecioCategoria(
    PrecioCategoria precioCategoria,
    String subscriptionId,
    String mainId,
  ) {
    return SubscriptionIndividual(
      id: '${precioCategoria.id}_${DateTime.now().millisecondsSinceEpoch}',
      categoriaId: precioCategoria.id,
      categoria: precioCategoria.category,
      precioCents: precioCategoria.priceCents,
      mainId: mainId,
      subscriptionId: subscriptionId,
    );
  }

  void updateSubscriberInfo({
    required String name,
    required String lastName,
    required String documentType,
    required String documentId,
    required String cellphone,
    required String email,
    bool isMain = false,
    bool isChild = false,
  }) {
    subscriberName = name;
    subscriberLastName = lastName;
    subscriberDocumentType = documentType;
    subscriberDocumentId = documentId;
    subscriberCellphone = cellphone;
    subscriberEmail = email;
    isMainSubscriber = isMain;
    isChildSubscriber = isChild;
  }

  bool get hasSubscriberInfo =>
      subscriberName != null &&
      subscriberName!.isNotEmpty &&
      subscriberLastName != null &&
      subscriberLastName!.isNotEmpty;

  String get displayName =>
      hasSubscriberInfo ? '$subscriberName $subscriberLastName' : 'Sin asignar';

  Map<String, dynamic> toJson() {
    String categoria = this.categoria;

    if (this.categoria.contains('Adulto')) {
      categoria = 'Adulto';
    } else if (this.categoria.contains('Juvenil')) {
      categoria = 'Juvenil';
    } else if (this.categoria.contains('Niño')) {
      categoria = 'Niño';
    } else if (this.categoria.contains('Tercera')) {
      categoria = 'Tercera edad';
    }

    String documentType = subscriberDocumentType ?? 'cedula';

    if (documentType.toLowerCase().contains("cédula")) {
      documentType = 'cedula';
    } else if (documentType.toLowerCase().contains("pasaporte")) {
      documentType = 'pasaporte';
    } else if (documentType.toLowerCase().contains("ruc")) {
      documentType = 'ruc';
    }

    return {
      'names': subscriberName,
      'last_names': subscriberLastName,
      'document_type': documentType,
      'document_id': subscriberDocumentId,
      'cellphone': subscriberCellphone,
      'price_cents': precioCents,
      'price': decimalStringFromCents(precioCents),
      'email': subscriberEmail,
      'logic': logic,
      'main': mainId,
      'abono': subscriptionId,
      'isMain': isMainSubscriber,
      'isChild': isChildSubscriber,
      'type': categoria,
      'categoryId': categoriaId,
    };
  }
}

/// Carrito híbrido que maneja tanto cantidades por categoría como suscripciones individuales
class SubscriptionCart {
  final String subscriptionId;
  final String subscriptionName;

  // Ítems por categoría (para incrementar/decrementar cantidades)
  final List<SubscriptionCartItem> items = [];

  // Suscripciones individuales (cuando se asignan personas específicas)
  final List<SubscriptionIndividual> individualSubscriptions = [];

  final List<PrecioCategoria> availableCategories;

  SubscriptionCart({
    required this.subscriptionId,
    required this.subscriptionName,
    required this.availableCategories,
  }) {
    // Inicializar items con todas las categorías disponibles
    for (final categoria in availableCategories) {
      items.add(SubscriptionCartItem.fromPrecioCategoria(categoria));
    }
  }

  factory SubscriptionCart.fromSubscription(Subscription subscription) {
    return SubscriptionCart(
      subscriptionId: subscription.id,
      subscriptionName: subscription.nombre,
      availableCategories: subscription.preciosCategorias,
    );
  }

  // Getters que combinan ambos sistemas
  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.cantidad) +
      individualSubscriptions.length;

  int get totalPriceCents =>
      individualSubscriptions.fold(0, (sum, item) => sum + item.precioCents);

  /// Total en double SOLO para UI.
  double get totalPrice => doubleFromCents(totalPriceCents);

  bool get hasSelectedItems =>
      items.any((item) => item.cantidad > 0) ||
      individualSubscriptions.isNotEmpty;

  List<SubscriptionCartItem> get selectedItems =>
      items.where((item) => item.cantidad > 0).toList();

  /// Incrementa la cantidad de un ítem por categoría
  void incrementarItem(String categoriaId) {
    final item = obtenerItemPorCategoria(categoriaId);
    if (item != null) {
      item.cantidad++;
    }
  }

  /// Decrementa la cantidad de un ítem por categoría
  void decrementarItem(String categoriaId) {
    final item = obtenerItemPorCategoria(categoriaId);
    if (item != null && item.cantidad > 0) {
      item.cantidad--;
    }
  }

  /// Obtiene un ítem por ID de categoría
  SubscriptionCartItem? obtenerItemPorCategoria(String categoriaId) {
    try {
      return items.firstWhere((item) => item.categoriaId == categoriaId);
    } catch (e) {
      return null;
    }
  }

  /// Limpia todas las cantidades y suscripciones
  void resetearTodos() {
    for (final item in items) {
      item.cantidad = 0;
    }
    individualSubscriptions.clear();
  }

  /// Obtiene una categoría por ID (para referencia en UI)
  PrecioCategoria? obtenerCategoriaPorId(String categoriaId) {
    try {
      return availableCategories.firstWhere((cat) => cat.id == categoriaId);
    } catch (e) {
      return null;
    }
  }

  /// Agrega una nueva suscripción individual
  void agregarSuscripcionIndividual(SubscriptionIndividual subscription) {
    individualSubscriptions.add(subscription);
  }

  /// Elimina una suscripción individual específica
  void eliminarSuscripcionIndividual(String subscriptionId) {
    individualSubscriptions.removeWhere((s) => s.id == subscriptionId);
  }

  /// Obtiene todas las suscripciones individuales de una categoría específica
  List<SubscriptionIndividual> obtenerSuscripcionesPorCategoria(
    String categoriaId,
  ) {
    return individualSubscriptions
        .where((s) => s.categoriaId == categoriaId)
        .toList();
  }

  /// Obtiene la cantidad total de suscripciones por categoría (ítem cantidad + individuales)
  int obtenerCantidadTotalPorCategoria(String categoriaId) {
    final itemCount = obtenerItemPorCategoria(categoriaId)?.cantidad ?? 0;
    final individualCount = obtenerSuscripcionesPorCategoria(
      categoriaId,
    ).length;
    return itemCount + individualCount;
  }

  /// Convierte un ítem con cantidad en suscripciones individuales
  List<SubscriptionIndividual> convertirItemASuscripciones(
    String categoriaId,
    String subscriptionId,
    String mainId,
  ) {
    final item = obtenerItemPorCategoria(categoriaId);
    if (item == null || item.cantidad == 0) return [];

    final suscripciones = <SubscriptionIndividual>[];
    final categoria = obtenerCategoriaPorId(categoriaId);

    if (categoria != null) {
      for (int i = 0; i < item.cantidad; i++) {
        suscripciones.add(
          SubscriptionIndividual.fromPrecioCategoria(
            categoria,
            subscriptionId,
            mainId,
          ),
        );
      }
      // Limpiar el ítem ya que se convirtió a suscripciones individuales
      item.cantidad = 0;
    }

    return suscripciones;
  }

  /// Verifica si un documento ya está siendo usado por otra suscripción
  bool documentoYaExiste(String documentoId, {String? excludeSubscriptionId}) {
    return individualSubscriptions.any(
      (subscription) =>
          subscription.subscriberDocumentId == documentoId &&
          subscription.id != excludeSubscriptionId,
    );
  }

  /// Obtiene la suscripción que está usando un documento específico
  SubscriptionIndividual? obtenerSuscripcionPorDocumento(String documentoId) {
    try {
      return individualSubscriptions.firstWhere(
        (subscription) => subscription.subscriberDocumentId == documentoId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Verifica si se puede agregar una suscripción con el documento dado
  ValidationResult validarDocumento(
    String documentoId, {
    String? excludeSubscriptionId,
  }) {
    if (documentoYaExiste(
      documentoId,
      excludeSubscriptionId: excludeSubscriptionId,
    )) {
      final existingSub = obtenerSuscripcionPorDocumento(documentoId);
      return ValidationResult(
        isValid: false,
        message:
            'El documento $documentoId ya está asignado a ${existingSub?.displayName ?? "otra suscripción"} en la categoría ${existingSub?.categoria ?? ""}',
      );
    }
    return ValidationResult(isValid: true);
  }

  /// Agrega una suscripción individual con validación de documento
  ValidationResult agregarSuscripcionIndividualConValidacion(
    SubscriptionIndividual subscription,
  ) {
    // Validar documento si está asignado
    if (subscription.subscriberDocumentId != null &&
        subscription.subscriberDocumentId!.isNotEmpty) {
      final validation = validarDocumento(subscription.subscriberDocumentId!);
      if (!validation.isValid) {
        return validation;
      }
    }

    // Si la validación pasa, agregar la suscripción
    agregarSuscripcionIndividual(subscription);
    return ValidationResult(
      isValid: true,
      message: 'Suscripción agregada exitosamente',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subscriptionId': subscriptionId,
      'subscriptionName': subscriptionName,
      'items': items.map((item) => item.toJson()).toList(),
      'individualSubscriptions': individualSubscriptions
          .map((s) => s.toJson())
          .toList(),
    };
  }

  @override
  String toString() {
    return 'SubscriptionCart(name: $subscriptionName, totalItems: $totalItems, totalPrice: $totalPrice, itemsWithQuantity: ${selectedItems.length}, individualSubs: ${individualSubscriptions.length})';
  }
}
