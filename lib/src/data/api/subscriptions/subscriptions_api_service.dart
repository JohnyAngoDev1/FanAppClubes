import 'dart:convert';
import 'dart:developer';

import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:fan_app_base/utils/http_utils.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionsApiService {
  static Future<Map<String, dynamic>> requestDeUnaPayment(
    String serviceLabel,
    String serviceId,
  ) async {
    log('Request de una payment API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.deUnaRequestPaymentAbonadoUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = jsonEncode({serviceLabel: serviceId, 'ruc': Global.clubRuc});
      log("body $body");
      final client = http.Client();
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      client.close();

      log(response.body);

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> checkSubscriberAvailability(
    String documentId,
  ) async {
    log('Check subscriber availability API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = '${ApiConstants.subscriberUrl}/filter';
      final url = Uri.parse(uri);
      log("url $url");
      final body = json.encode({'document_id': documentId});
      log("body $body");
      final client = http.Client();
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      client.close();

      log(response.body);

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> fetchSubscriptions() async {
    log('Get all subscriptions API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.subscriptionsUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final client = http.Client();
      final response = await client.get(url, headers: requestHeaders);
      client.close();

      log(response.body);

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> addSubscriptions(
    Map<String, dynamic> subscriptionsData,
  ) async {
    log('Add subscriptions API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.buySubscriptionsUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = json.encode(subscriptionsData);
      log("body $body");
      final client = http.Client();
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      client.close();

      log(response.body);

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return HttpUtils.defaultResponse(e: e);
    }
  }
}
