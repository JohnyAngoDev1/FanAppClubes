import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:fan_app_base/helpers/money_cents.dart';

class Subscription {
  final String id;
  final Map<String, dynamic>? empresa;
  final String nombre;
  final int precioBaseCents;
  final bool incluyeIva;
  final String? logoUrl;
  final List<PrecioCategoria> preciosCategorias;
  final List<Beneficio> beneficios;
  final String color;
  final List<CrossSellCatalog> crossSellCatalogs;
  final DateTime createdAt;
  final DateTime updatedAt;

  Subscription({
    required this.id,
    this.empresa,
    required this.nombre,
    required this.precioBaseCents,
    this.incluyeIva = false,
    this.logoUrl,
    required this.color,
    required this.preciosCategorias,
    required this.beneficios,
    required this.crossSellCatalogs,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    final empresa = json['empresa'] != null && json['empresa'] is! String
        ? Map<String, dynamic>.from(json['empresa'])
        : null;
    return Subscription(
      id: json['_id'],
      empresa: empresa,
      nombre: json['nombre'],
      color: json['color'] ?? '#FFFFFF',
      precioBaseCents: centsFromDynamic(json['precio_base']),
      incluyeIva: json['incluye_iva'] ?? false,
      logoUrl: json['logo_url'],
      preciosCategorias: (json['precios_categoria'] as List)
          .map((e) => PrecioCategoria.fromJson(e))
          .toList(),
      beneficios: (json['beneficios'] as List)
          .map((e) => Beneficio.fromJson(e))
          .toList(),
      crossSellCatalogs: json['cross_sell_catalogs'] != null
          ? (json['cross_sell_catalogs'] as List)
                .map((e) => CrossSellCatalog.fromJson(e))
                .toList()
          : [],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Color get colorAsColor => hexOrRGBToColor(color);

  /// Precio base en double SOLO para UI. Para cálculos usa [precioBaseCents].
  double get precioBase => doubleFromCents(precioBaseCents);

  // Helper methods to get specific prices (CENTAVOS)
  int get adultoPriceCents => preciosCategorias
      .firstWhere((p) => p.mainCategory, orElse: () => preciosCategorias.first)
      .priceCents;

  int get juvenilPriceCents => preciosCategorias
      .firstWhere(
        (p) => p.category == 'Juvenil',
        orElse: () => preciosCategorias.first,
      )
      .priceCents;

  int get ninePriceCents => preciosCategorias
      .firstWhere(
        (p) => p.category == 'Niño',
        orElse: () => preciosCategorias.first,
      )
      .priceCents;

  int get terceraEdadPriceCents => preciosCategorias
      .firstWhere(
        (p) => p.category == 'TerceraEdadYDiscapacidad',
        orElse: () => preciosCategorias.first,
      )
      .priceCents;

  // Compatibilidad para UI (evita usar en cálculos)
  double get adultoPrice => doubleFromCents(adultoPriceCents);
  double get juvenilPrice => doubleFromCents(juvenilPriceCents);
  double get ninePrice => doubleFromCents(ninePriceCents);
  double get terceraEdadPrice => doubleFromCents(terceraEdadPriceCents);

  List<String> get beneficiosTextos => beneficios.map((b) => b.text).toList();
}

class PrecioCategoria {
  final String id;
  final bool mainCategory;
  final String category;
  final String? ageRange;
  final int priceCents;

  /// Precio en double SOLO para UI. Para cálculos usa [priceCents].
  double get price => doubleFromCents(priceCents);

  PrecioCategoria({
    required this.id,
    required this.mainCategory,
    required this.category,
    this.ageRange,
    required this.priceCents,
  });

  factory PrecioCategoria.fromJson(Map<String, dynamic> json) {
    return PrecioCategoria(
      id: json['_id'],
      mainCategory: json['main_category'],
      category: json['category'],
      ageRange: json['age_range'],
      priceCents: centsFromDynamic(json['price']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'main_category': mainCategory,
      'category': category,
      'age_range': ageRange,
      'price': {'\$numberDecimal': decimalStringFromCents(priceCents)},
    };
  }
}

class Beneficio {
  final String id;
  final String text;

  Beneficio({required this.id, required this.text});

  factory Beneficio.fromJson(Map<String, dynamic> json) {
    return Beneficio(id: json['_id'], text: json['text']);
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'text': text};
  }
}

class Empresa {
  final String id;
  final String razonSocial;
  final String nombreComercial;
  final String direccionMatriz;
  final String ruc;
  final String email;
  final String telefono;
  final String? logo;
  final int iva;
  final int codigoIva;
  final int estado;
  final bool obligatorioContabilidad;
  final bool requiereFacturacion;
  final List<DatosFacturacion> datosFacturacion;
  final String logic;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? maxTicket;

  Empresa({
    required this.id,
    required this.razonSocial,
    required this.nombreComercial,
    required this.direccionMatriz,
    required this.ruc,
    required this.email,
    required this.telefono,
    this.logo,
    required this.iva,
    required this.codigoIva,
    required this.estado,
    required this.obligatorioContabilidad,
    required this.requiereFacturacion,
    required this.datosFacturacion,
    required this.logic,
    required this.createdAt,
    required this.updatedAt,
    this.maxTicket,
  });

  factory Empresa.fromJson(Map<String, dynamic> json) {
    return Empresa(
      id: json['_id'],
      razonSocial: json['razon_social'],
      nombreComercial: json['nombre_comercial'],
      direccionMatriz: json['direccion_matriz'],
      ruc: json['ruc'],
      email: json['email'],
      telefono: json['telefono'],
      logo: json['logo'],
      iva: json['iva'],
      codigoIva: json['codigo_iva'],
      estado: json['estado'],
      obligatorioContabilidad: json['obligatorio_contabilidad'],
      requiereFacturacion: json['requiere_facturacion'],
      datosFacturacion: (json['datos_facturacion'] as List)
          .map((e) => DatosFacturacion.fromJson(e))
          .toList(),
      logic: json['logic'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      maxTicket: json['maxTicket'],
    );
  }
}

class DatosFacturacion {
  final String id;
  final String numeroDocumento;
  final String nombres;
  final String email;
  final String celular;
  final String direccion;

  DatosFacturacion({
    required this.id,
    required this.numeroDocumento,
    required this.nombres,
    required this.email,
    required this.celular,
    required this.direccion,
  });

  factory DatosFacturacion.fromJson(Map<String, dynamic> json) {
    return DatosFacturacion(
      id: json['_id'],
      numeroDocumento: json['numero_documento'],
      nombres: json['nombres'],
      email: json['email'],
      celular: json['celular'],
      direccion: json['direccion'],
    );
  }
}

class CrossSellCatalog {
  final String id;
  final String empresa;
  final String name;
  final String type;
  final List<Product> products;
  final String logic;
  final DateTime createdAt;
  final DateTime updatedAt;

  CrossSellCatalog({
    required this.id,
    required this.empresa,
    required this.name,
    required this.type,
    required this.products,
    required this.logic,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CrossSellCatalog.fromJson(Map<String, dynamic> json) {
    return CrossSellCatalog(
      id: json['_id'],
      empresa: json['empresa'],
      name: json['name'],
      type: json['type'],
      products: (json['products'] as List)
          .map((e) => Product.fromJson(e))
          .toList(),
      logic: json['logic'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'empresa': empresa,
      'name': name,
      'type': type,
      'products': products.map((e) => e.toJson()).toList(),
      'logic': logic,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class Product {
  final String id;
  final String empresa;
  final String name;
  final String description;
  final int priceCents;

  /// Precio en double SOLO para UI. Para cálculos usa [priceCents].
  double get price => doubleFromCents(priceCents);
  final List<String> images;
  final List<String> channels;
  final List<ProductVariant> variants;
  final String? sku;
  final String logic;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.empresa,
    required this.name,
    required this.description,
    required this.priceCents,
    required this.images,
    required this.channels,
    required this.variants,
    this.sku,
    required this.logic,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'],
      empresa: json['empresa'],
      name: json['name'],
      description: json['description'],
      priceCents: centsFromDynamic(json['price']),
      images: List<String>.from(json['images'] ?? []),
      channels: List<String>.from(json['channels'] ?? []),
      variants: json['variants'] != null
          ? (json['variants'] as List)
                .map((e) => ProductVariant.fromJson(e))
                .toList()
          : [],
      sku: json['sku'],
      logic: json['logic'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'empresa': empresa,
      'name': name,
      'description': description,
      'price': {'\$numberDecimal': decimalStringFromCents(priceCents)},
      'images': images,
      'channels': channels,
      'variants': variants.map((e) => e.toJson()).toList(),
      'sku': sku,
      'logic': logic,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class ProductVariant {
  final String id;
  final String size;
  final String color;
  final String gender;
  final int priceCents;

  /// Precio en double SOLO para UI. Para cálculos usa [priceCents].
  double get price => doubleFromCents(priceCents);
  final int stock;
  final String? sku;
  final List<String> images;
  final String logic;

  ProductVariant({
    required this.id,
    required this.size,
    required this.color,
    required this.gender,
    required this.priceCents,
    required this.stock,
    this.sku,
    required this.images,
    required this.logic,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['_id'],
      size: json['size'],
      color: json['color'],
      gender: json['gender'],
      priceCents: centsFromDynamic(json['price']),
      stock: json['stock'],
      sku: json['sku'],
      images: List<String>.from(json['images'] ?? []),
      logic: json['logic'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'size': size,
      'color': color,
      'gender': gender,
      'price': {'\$numberDecimal': decimalStringFromCents(priceCents)},
      'stock': stock,
      'sku': sku,
      'images': images,
      'logic': logic,
    };
  }
}
