import 'dart:convert';
import 'dart:developer';
import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:fan_app_base/utils/http_utils.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TicketsApiService {
  static Future<Map<String, dynamic>> fetchAllTickets() async {
    log('Get all tickets API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.ticketsUrl;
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

  static Future<Map<String, dynamic>> requestDeUnaPaymentInfo(
    Map<String, dynamic> data,
  ) async {
    log('Request de una payment info API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.deUnaPaymentInfoUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = jsonEncode(data);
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

      String uri = ApiConstants.deUnaRequestPaymentUrl;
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

  static Future<Map<String, dynamic>> getUserTicketsCount(
    String matchId,
    String userUuid,
  ) async {
    log('Get user tickets count per match API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.ticketsCountUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = jsonEncode({'user': userUuid, 'match': matchId});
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

  static Future<Map<String, dynamic>> getTicketFilter(
    Map<String, dynamic> filter, {
    bool self = false,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.ticketsFilterUrl;
      final url = Uri.parse(uri);
      log("url $url");
      if (self) {
        final userUuid = prefs.getString('uuid') ?? '';
        filter['user'] = userUuid;
      }
      final body = jsonEncode(filter);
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

  static Future<Map<String, dynamic>> insertTicket(
    Map<String, dynamic> ticketData,
  ) async {
    log('Buy ticket API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.ticketsUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = jsonEncode(ticketData);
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

  static Future<Map<String, dynamic>> validateDiscountCode(
    String code,
    double total,
  ) async {
    log('Validate discount code API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.discountCodeValidateUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = jsonEncode({'code': code, 'total': total});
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
