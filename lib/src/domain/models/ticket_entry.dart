import 'dart:convert';

import 'package:fan_app_base/src/domain/models/match.dart' as mtc;

class TicketEntry {
  /// Serializa una lista de mapas (toJson) a String
  static String encodeList(List<Map<String, dynamic>> ticketsJson) {
    return json.encode(ticketsJson);
  }

  /// Deserializa un String a una lista de TicketEntry
  static List<TicketEntry> decodeList(String ticketsString) {
    final List<dynamic> decoded = json.decode(ticketsString);
    return decoded.map((json) => TicketEntry.fromJson(json)).toList();
  }

  String id;
  mtc.Match match;
  dynamic user;
  List<Area> areas;
  String status;
  num total;
  num subtotal;
  num finalDescuento;
  num iva;
  num impuestoMunicipal;
  DiscountCode? discountCode;
  String logic;
  BillingData billingData;
  Map<String, dynamic>? abonado;
  DateTime createdAt;
  DateTime updatedAt;

  TicketEntry({
    this.id = '',
    required this.match,
    required this.user,
    required this.areas,
    this.status = 'pending',
    this.discountCode,
    this.logic = '',
    this.total = 0.0,
    this.subtotal = 0.0,
    this.finalDescuento = 0.0,
    this.iva = 0.0,
    this.impuestoMunicipal = 0.0,
    this.abonado,
    required this.billingData,
    required this.createdAt,
    required this.updatedAt,
  });

  //to Map
  Map<String, dynamic> toJson() {
    return {
      'match': match.toJson(),
      'user': user,
      'areas': areas.map((x) => x.toJson()).toList(),
      'status': status,
      'total': total,
      'subtotal': subtotal,
      'finalDescuento': finalDescuento,
      'iva': iva,
      'impuestoMunicipal': impuestoMunicipal,
      'discountCode': discountCode,
      'abonado': abonado,
      'billingData': billingData.toJson(),
    };
  }

  //from Map
  factory TicketEntry.fromJson(Map<String, dynamic> map) {
    try {
      final id = map['_id'] ?? "";
      if (map['match'] == null) {
        throw Exception("Missing 'match' in $id");
      }
      final match = mtc.Match.fromJson(map['match']);
      final user = map['user'];
      if (map['areas'] == null || map['areas'] is! List) {
        throw Exception("Missing 'areas' in $id");
      }
      final areas = List<Area>.from(map['areas']?.map((x) => Area.fromJson(x)));
      final status = map['status'] ?? 'pending';
      if (map['discountCode'] != null && map['discountCode'] is Map) {
        map['discountCode'].addAll({'args': " for $id"});
      }

      final discountCode = map['discountCode'] != null
          ? DiscountCode.fromJson(map['discountCode'])
          : null;

      if (map['billingData'] == null) {
        throw Exception("Missing 'billingData' in $id");
      }
      final billingData = BillingData.fromJson(map['billingData']);

      final total = double.tryParse(map['total'].toString()) ?? 0.0;
      final subtotal = double.tryParse(map['subtotal'].toString()) ?? 0.0;
      final finalDescuento =
          double.tryParse(map['finaldescuento'].toString()) ?? 0.0;
      final iva = double.tryParse(map['iva'].toString()) ?? 0.0;
      final impuestoMunicipal =
          double.tryParse(map['impuesto_municipal'].toString()) ?? 0.0;

      final abonado = map['abonado'];

      final createdAt =
          DateTime.tryParse(map['createdAt'] ?? "") ?? DateTime.now();

      final updatedAt =
          DateTime.tryParse(map['updatedAt'] ?? "") ?? DateTime.now();

      return TicketEntry(
        id: id,
        match: match,
        user: user,
        areas: areas,
        status: status,
        total: total,
        subtotal: subtotal,
        finalDescuento: finalDescuento,
        iva: iva,
        impuestoMunicipal: impuestoMunicipal,
        discountCode: discountCode,
        billingData: billingData,
        abonado: abonado,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } catch (e) {
      rethrow;
    }
  }
}

class Area {
  String area;
  double price;
  List<Attendee> attendees;
  String id;

  Area({
    required this.area,
    required this.price,
    required this.attendees,
    this.id = '',
  });

  factory Area.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['_id'] ?? '';
      final String? area = json['area'];
      if (area == null) {
        throw Exception("Missing 'area' in $id");
      }
      final double price = double.tryParse(json['price'].toString()) ?? 0.0;
      return Area(
        area: area,
        price: price,
        attendees: List<Attendee>.from(
          json['attendees'].map((x) => Attendee.fromJson(x)),
        ),
        id: id,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'area': area,
      'price': price,
      'attendees': List<dynamic>.from(attendees.map((x) => x.toJson())),
    };
  }

  //to JsonList
  static List<Map<String, dynamic>> toJsonList(List<Area> areas) {
    return areas.map((area) => area.toJson()).toList();
  }

  //from JsonList
  static List<Area> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => Area.fromJson(json)).toList();
  }
}

class Attendee {
  String type;
  String row;
  int seat;
  double discount;
  double finalPrice;
  bool used;
  String? usedAt;
  String? usedBy;
  String? id;
  String? ticketCode;
  bool aplicaDescuentoPorMembresia;
  DateTime createdAt;
  DateTime updatedAt;
  bool isAbonado;
  bool isChild;
  int ticketNumber;

  Attendee({
    required this.type,
    required this.discount,
    required this.finalPrice,
    this.row = '',
    this.seat = 0,
    this.used = false,
    this.usedAt,
    this.usedBy,
    this.id,
    this.isAbonado = false,
    this.isChild = false,
    this.aplicaDescuentoPorMembresia = false,
    required this.createdAt,
    required this.updatedAt,
    this.ticketCode,
    this.ticketNumber = 0,
  });

  factory Attendee.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['_id'] ?? '';
      final String? type = json['type'];
      if (type == null) {
        throw Exception("Missing 'type' in $id");
      }

      double discount = 0.0;
      double finalPrice = 0.0;

      final dynamic discountField = json['discount'];
      final dynamic finalPriceField = json['finalPrice'];

      if (discountField is Map) {
        final Map<String, dynamic> discountMap =
            json['discount'] ?? {'\$numberDecimal': '0.0'};
        discount = double.parse(discountMap['\$numberDecimal']);
      } else {
        discount = double.tryParse(json['discount'].toString()) ?? 0.0;
      }

      if (finalPriceField is Map) {
        final Map<String, dynamic> finalPriceMap =
            json['finalPrice'] ?? {'\$numberDecimal': '0.0'};
        finalPrice = double.parse(finalPriceMap['\$numberDecimal']);
      } else {
        finalPrice = double.tryParse(json['finalPrice'].toString()) ?? 0.0;
      }

      final bool used = json['used'] ?? false;
      final String? usedAt = json['usedAt'];
      final String? usedBy = json['usedBy'];
      final String row = json['row'] ?? json['fila'] ?? '';
      final int seat = json['seat'] ?? json['asiento'] ?? 0;
      final String? ticketCode = json['ticketCode'];
      final bool aplicaDescuentoPorMembresia =
          json['aplicaDescuentoPorMembresia'] ?? false;
      final DateTime createdAt =
          DateTime.tryParse(json['createdAt'] ?? "") ?? DateTime.now();
      final DateTime updatedAt =
          DateTime.tryParse(json['updatedAt'] ?? "") ?? DateTime.now();
      final bool isAbonado = json['isAbonado'] ?? false;
      final bool isChild = json['isChild'] ?? false;
      final int ticketNumber = json['ticketNumber'] ?? 0;

      return Attendee(
        type: type,
        discount: discount,
        finalPrice: finalPrice,
        row: row,
        seat: seat,
        used: used,
        usedAt: usedAt,
        usedBy: usedBy,
        id: id,
        ticketCode: ticketCode,
        aplicaDescuentoPorMembresia: aplicaDescuentoPorMembresia,
        isAbonado: isAbonado,
        isChild: isChild,
        ticketNumber: ticketNumber,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'discount': discount,
      'finalPrice': finalPrice,
      'row': row,
      'seat': seat,
      'used': used,
      'usedAt': usedAt,
      'usedBy': usedBy,
      'aplicaDescuentoPorMembresia': aplicaDescuentoPorMembresia,
      'isAbonado': isAbonado,
      'isChild': isChild,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'ticketCode': ticketCode,
      'ticketNumber': ticketNumber,
    };
  }

  Map<String, dynamic> toJsonCreation() {
    return {
      'type': type,
      'discount': discount,
      'finalPrice': finalPrice,
      'aplicaDescuentoPorMembresia': aplicaDescuentoPorMembresia,
    };
  }
}

class DiscountCode {
  String codigo;
  double descuento;

  DiscountCode({required this.codigo, required this.descuento});

  factory DiscountCode.fromJson(Map<String, dynamic> json) {
    final String? codigo = json['codigo'];
    final args = json['args'] ?? "";
    if (codigo == null) {
      throw Exception("Missing 'codigo' in DiscountCode$args");
    }
    final double descuento =
        double.tryParse(json['descuento'].toString()) ?? 0.0;
    return DiscountCode(codigo: codigo, descuento: descuento);
  }

  Map<String, dynamic> toJson() {
    return {'codigo': codigo, 'descuento': descuento};
  }
}

class BillingData {
  String fullName;
  String dni;
  String email;
  String address;
  String phone;

  BillingData({
    required this.fullName,
    required this.dni,
    required this.email,
    required this.address,
    required this.phone,
  });

  factory BillingData.fromJson(Map<String, dynamic> json) {
    return BillingData(
      fullName: json['fullName'],
      dni: json['dni'],
      email: json['email'],
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'dni': dni,
      'email': email,
      'address': address,
      'phone': phone,
    };
  }
}

List<TicketEntry> parseTickets(String responseBody) {
  final parsed = json.decode(responseBody)['data'] as List;
  return parsed.map((json) => TicketEntry.fromJson(json)).toList();
}

String ticketEntryListToJson(List<TicketEntry> data) =>
    json.encode(data.map((e) => e.toJson()).toList());
