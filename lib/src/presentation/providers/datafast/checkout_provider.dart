import 'dart:convert';
import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

final checkoutProvider = AsyncNotifierProvider<CheckoutNotifier, String?>(
  () => CheckoutNotifier(),
);

class CheckoutNotifier extends AsyncNotifier<String?> {
  final String backendUrl = ApiConstants.gatewayUrl;

  String? _checkoutId;

  String? get checkoutId => _checkoutId;

  @override
  Future<String?> build() async {
    return null;
  }

  Future<String?> startCheckout() async {
    state = const AsyncLoading();

    final body = {
      "amount": "1.00",
      "documentId": "1723781074",
      "firstName": "Johny",
      "middleName": "Patricio",
      "lastName": "Ango",
      "email": "johny.ango.y@gmail.ec",
      "ipAddress": "198.162.1.1",
      "phone": "0978760521",
      "transactionId": DateTime.now().millisecondsSinceEpoch.toString(),
      "billingStreet": "Quito",
      "billingCountry": "EC",
      "shippingStreet": "Quito",
      "shippingCountry": "EC",
      "cart": [
        {
          "name": "Coca Cola",
          "description": "Bebida gaseosa",
          "quantity": 1,
          "price": 1.00,
        },
      ],
      "valueTotalBase0": "1.00",
      "valueTotalIVA": "0.00",
      "valueIVA": "0.00",
    };

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';
      Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };
      final url = Uri.parse('$backendUrl/ckeckout');

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final data = responseBody['data'];
        _checkoutId = data['id'];
        final redirectUrl =
            'https://msdk.datafast-uat.com/checkout/index.html?checkoutId=$_checkoutId';

        state = AsyncData(redirectUrl);
        return redirectUrl;
      } else {
        state = AsyncError('Error al crear checkout', StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncError(e, st);
    }

    return null;
  }

  Future<String?> checkStatus() async {
    if (_checkoutId == null) return null;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    final response = await http.post(
      Uri.parse('$backendUrl/status'),
      headers: {'Content-Type': 'application/json', 'Authorization': token},
      body: jsonEncode({"checkoutId": _checkoutId}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['status'];
    }

    return 'Error';
  }
}
