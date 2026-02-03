import 'dart:convert';
import 'dart:developer';

import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:fan_app_base/utils/http_utils.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum SubmissionType { tickets, abono }

class SatisfactionFormApiService {
  Future<Map<String, dynamic>> submitSatisfactionForm(
    int rating,
    String comments,
    SubmissionType submissionType,
  ) async {
    log('Submit satisfaction form API call');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('token') ?? '';

      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Authorization': token,
      };

      String uri = ApiConstants.satisfactionSurveyUrl;
      final url = Uri.parse(uri);
      log("url $url");
      final body = jsonEncode({
        'rating': rating,
        'comment': comments,
        'type': submissionType.name,
      });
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
