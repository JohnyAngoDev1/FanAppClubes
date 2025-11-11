// theme_repository.dart
import 'dart:convert';
import 'dart:developer';
import 'package:fan_app_base/src/domain/models/theme_config.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ThemeRepository {
  ThemeRepository(this.baseUrl);
  final String baseUrl;

  Future<ThemeConfig> fetchTheme({required String tenantId}) async {
    log('Get all matches by company API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      final url = Uri.parse(baseUrl);
      log("url $url");
      final body = json.encode({"empresa.ruc": tenantId});
      log("body $body");
      final client = http.Client();
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      client.close();

      // log(response.body);

      final Map<String, dynamic> responseJson = json.decode(
        utf8.decode(response.bodyBytes),
      );
      final List<Map<String, dynamic>> responseData =
          List<Map<String, dynamic>>.from(responseJson['data'] ?? []);
      if (responseData.isEmpty) {
        throw Exception('No theme data found for tenant $tenantId');
      }

      final first = responseData.first;
      final Map<String, dynamic> companyData = Map<String, dynamic>.from(
        first['empresa'] ?? {},
      );

      if (companyData.isEmpty) {
        throw Exception('No company data found in theme response');
      }

      return ThemeConfig.fromJson(companyData);
    } catch (e) {
      throw Exception('Error fetching theme: $e');
    }
  }
}
