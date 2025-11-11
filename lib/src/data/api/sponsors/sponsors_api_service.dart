import 'dart:convert';
import 'dart:developer';

import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:fan_app_base/utils/http_utils.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SponsorsApiService {
  static Future<Map<String, dynamic>> fetchSponsors() async {
    log('Get all sponsors API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.sponsorsUrl;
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
}
