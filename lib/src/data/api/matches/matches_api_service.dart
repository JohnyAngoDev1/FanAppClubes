import 'dart:convert';
import 'dart:developer';
import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:fan_app_base/utils/http_utils.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MatchesApiService {
  static Future<Map<String, dynamic>> fetchAllMatches() async {
    log('Get all matches API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.matchesUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final client = http.Client();
      final response = await client.get(url, headers: requestHeaders);
      client.close();

      // log(response.body);

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> fetchMatches() async {
    log('Get all matches by company API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.matchesFilterUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = json.encode({"empresa.ruc": Global.clubRuc});
      log("body $body");
      final client = http.Client();
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      client.close();

      // log(response.body);

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> fetchMatchDetails(String matchId) async {
    log('Get match details by ID API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = "${ApiConstants.matchesUrl}/$matchId";
      final url = Uri.parse(uri);
      log("url $url");
      final client = http.Client();
      final response = await client.get(url, headers: requestHeaders);
      client.close();

      // log(response.body);

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return HttpUtils.defaultResponse(e: e);
    }
  }
}
