// lib/helpers/money_cents.dart
//
// Utilidades mínimas para trabajar 100% en centavos (int) y evitar doubles en cálculos.
// Redondeo: HALF-UP a 2 decimales.

/// Convierte un decimal en texto (ej: "91.30", "91.3044", "1,234.56", "1.234,56")
/// a centavos (int) con redondeo HALF-UP a 2 decimales.
///
/// No usa double.
///
/// Reglas:
/// - Se admiten separadores de miles '.' o ','.
/// - El separador decimal se asume como el ÚLTIMO '.' o ',' encontrado.
/// - Si hay más de 2 decimales, redondea según el 3er decimal (half-up).
int centsFromDecimalString(String input) {
  var s = input.trim();

  // Signo
  var sign = 1;
  if (s.startsWith('-')) {
    sign = -1;
    s = s.substring(1).trim();
  } else if (s.startsWith('+')) {
    s = s.substring(1).trim();
  }

  // Eliminar espacios y símbolos comunes
  s = s.replaceAll(RegExp(r'[\s$€£]'), '');

  // Detectar separador decimal como el último '.' o ','
  final lastDot = s.lastIndexOf('.');
  final lastComma = s.lastIndexOf(',');

  int decIndex = -1;
  if (lastDot >= 0 || lastComma >= 0) {
    decIndex = (lastDot > lastComma) ? lastDot : lastComma;
  }

  String intPart;
  String fracPart;

  if (decIndex >= 0) {
    intPart = s.substring(0, decIndex);
    fracPart = s.substring(decIndex + 1);
  } else {
    intPart = s;
    fracPart = '';
  }

  // Quitar separadores de miles del entero
  intPart = intPart.replaceAll(RegExp(r'[.,]'), '');
  if (intPart.isEmpty) intPart = '0';

  // Dejar solo dígitos en la fracción
  fracPart = fracPart.replaceAll(RegExp(r'[^0-9]'), '');

  final units = int.parse(intPart);

  // Tomamos 3 decimales para decidir redondeo; rellenamos con ceros
  final f = ('${fracPart}000'); // garantiza length >= 3
  final d1 = f.isNotEmpty ? (f.codeUnitAt(0) - 48) : 0;
  final d2 = f.length > 1 ? (f.codeUnitAt(1) - 48) : 0;
  final d3 = f.length > 2 ? (f.codeUnitAt(2) - 48) : 0;

  var cents = d1 * 10 + d2;
  if (d3 >= 5) cents += 1; // half-up

  // Carry si se fue a 100
  var carry = 0;
  if (cents >= 100) {
    cents -= 100;
    carry = 1;
  }

  return sign * ((units + carry) * 100 + cents);
}

/// Lee un valor que puede venir como:
/// - {"$numberDecimal": "91.3044"} (MongoDB Decimal128 export)
/// - String ("91.30")
/// - num (91.3)
/// y devuelve centavos (int) con HALF-UP.
///
/// Recomendación: en tu caso (Decimal128), siempre preferir el String del $numberDecimal.
int centsFromDynamic(dynamic value) {
  if (value == null) return 0;

  if (value is Map) {
    final v = value[r'$numberDecimal'];
    if (v is String) return centsFromDecimalString(v);
    if (v != null) return centsFromDecimalString(v.toString());
  }

  if (value is String) return centsFromDecimalString(value);

  // Si te llega num por algún motivo, lo convertimos a string fijo.
  if (value is num) return centsFromDecimalString(value.toString());

  return centsFromDecimalString(value.toString());
}

/// Convierte centavos a string con 2 decimales (sin símbolo).
String decimalStringFromCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final abs = cents.abs();
  final units = abs ~/ 100;
  final cent = abs % 100;
  return '$sign$units.${cent.toString().padLeft(2, '0')}';
}

/// Convierte centavos a double SOLO para UI (evita usarlo en cálculos).
double doubleFromCents(int cents) => cents / 100.0;

/// IVA sobre subtotal (en centavos) usando basis points (bps).
/// vatBps: 15% => 1500. HALF-UP.
/// Ej: vat = round(subtotal * 0.15)
int vatCentsOnTotal({required int subtotalCents, required int vatBps}) {
  final sign = subtotalCents < 0 ? -1 : 1;
  final abs = subtotalCents.abs();
  final vat = ((abs * vatBps) + 5000) ~/ 10000; // half-up
  return sign * vat;
}

/// Total con IVA (si no incluye IVA). Todo en centavos.
int totalCentsWithVat({required int subtotalCents, required int vatBps}) {
  return subtotalCents +
      vatCentsOnTotal(subtotalCents: subtotalCents, vatBps: vatBps);
}

/// Si el precio YA incluye IVA (gross), calcula la base imponible (net) y el IVA.
/// Útil para desglosar en facturación.
///
/// Fórmulas (en centavos, HALF-UP):
/// net = round( gross * 10000 / (10000 + vatBps) )
/// iva = gross - net
int netCentsFromGross({required int grossCents, required int vatBps}) {
  final sign = grossCents < 0 ? -1 : 1;
  final abs = grossCents.abs();
  final denom = 10000 + vatBps;
  final net = ((abs * 10000) + (denom ~/ 2)) ~/ denom; // half-up
  return sign * net;
}

int vatCentsFromGross({required int grossCents, required int vatBps}) {
  final net = netCentsFromGross(grossCents: grossCents, vatBps: vatBps);
  return grossCents - net;
}
