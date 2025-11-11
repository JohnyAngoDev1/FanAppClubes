import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:flutter/material.dart';

class Subscription {
  final String id;
  final Map<String, dynamic>? empresa;
  final String nombre;
  final double precioBase;
  final String? logoUrl;
  final List<PrecioCategoria> preciosCategorias;
  final List<Beneficio> beneficios;
  final String color;
  final DateTime createdAt;
  final DateTime updatedAt;

  Subscription({
    required this.id,
    this.empresa,
    required this.nombre,
    required this.precioBase,
    this.logoUrl,
    required this.color,
    required this.preciosCategorias,
    required this.beneficios,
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
      precioBase: double.parse(json['precio_base']?['\$numberDecimal'] ?? '0'),
      logoUrl: json['logo_url'],
      preciosCategorias: (json['precios_categoria'] as List)
          .map((e) => PrecioCategoria.fromJson(e))
          .toList(),
      beneficios: (json['beneficios'] as List)
          .map((e) => Beneficio.fromJson(e))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Color get colorAsColor => hexOrRGBToColor(color);

  // Helper methods to get specific prices
  double get adultoPrice => preciosCategorias
      .firstWhere((p) => p.mainCategory, orElse: () => preciosCategorias.first)
      .price;

  double get juvenilPrice => preciosCategorias
      .firstWhere(
        (p) => p.category == 'Juvenil',
        orElse: () => preciosCategorias.first,
      )
      .price;

  double get ninePrice => preciosCategorias
      .firstWhere(
        (p) => p.category == 'Niño',
        orElse: () => preciosCategorias.first,
      )
      .price;

  double get terceraEdadPrice => preciosCategorias
      .firstWhere(
        (p) => p.category == 'TerceraEdadYDiscapacidad',
        orElse: () => preciosCategorias.first,
      )
      .price;

  List<String> get beneficiosTextos => beneficios.map((b) => b.text).toList();
}

class PrecioCategoria {
  final String id;
  final bool mainCategory;
  final String category;
  final String? ageRange;
  final double price;

  PrecioCategoria({
    required this.id,
    required this.mainCategory,
    required this.category,
    this.ageRange,
    required this.price,
  });

  factory PrecioCategoria.fromJson(Map<String, dynamic> json) {
    return PrecioCategoria(
      id: json['_id'],
      mainCategory: json['main_category'],
      category: json['category'],
      ageRange: json['age_range'],
      price: double.parse(json['price']?['\$numberDecimal'] ?? '0'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'main_category': mainCategory,
      'category': category,
      'age_range': ageRange,
      'price': {'\$numberDecimal': price.toString()},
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
