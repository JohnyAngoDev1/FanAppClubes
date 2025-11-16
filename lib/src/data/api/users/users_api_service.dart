import 'dart:convert';
import 'dart:developer';
import 'package:fan_app_base/services/image_upload_service.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:fan_app_base/utils/http_utils.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UsersApiService {
  static Future<Map<String, dynamic>> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final uuid = prefs.getString('uuid') ?? '';
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': 'en',
        'Authorization': token,
      };

      final url = Uri.parse("${ApiConstants.personasUrl}/$uuid");
      log("url $url");
      final client = http.Client();
      final response = await client.get(url, headers: requestHeaders);
      log("\n${response.body}");
      client.close();

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> getPersonaByEmail(
    String email,
    String? empresa,
  ) async {
    log('\nGet persona by email API call');
    try {
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': 'en',
      };

      log("url ${ApiConstants.personaFilterCustom}");

      final url = Uri.parse(ApiConstants.personaFilterCustom);
      final body = jsonEncode({
        "customToken": ApiConstants.customToken,
        "empresa": empresa,
        "email": email,
      });
      log("body $body");
      final client = http.Client();
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      log("\n${response.body}");
      client.close();

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  //update User
  static Future<Map<String, dynamic>> updateUser(
    Map<String, dynamic> userData, {
    XFile? image,
    String lang = "es",
    bool needsCustomToken = false,
  }) async {
    log('\nUser update API call');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      String uuid = prefs.getString('uuid') ?? '';
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': lang,
        'Authorization': token,
      };

      String endpoint = ApiConstants.personaUpdate;

      if (needsCustomToken) {
        userData.addAll({"customToken": ApiConstants.customToken});
        endpoint = ApiConstants.personaUpdateCustom;
        uuid = userData['_id'];
      }

      if (image != null) {
        final mimeType = lookupMimeType(image.path);
        final imgFormat = mimeType!.split("/")[1];
        final dateTimeNowIso = DateTime.now().toIso8601String();
        final imageName = "$uuid$dateTimeNowIso";
        const path = "users";

        final didUpload = await ImageUploadService().uploadImage(
          image,
          path,
          imageName,
          imgFormat,
        );

        if (didUpload) {
          final dateNow = DateTime.now();
          userData["foto"] =
              "${ApiConstants.s3UploadUrl}/$path/$imageName.$imgFormat";

          SharedService.photoUrl = userData["foto"];
          SharedService.userUpdatedAt = dateNow.toString();
          await prefs.setString('foto', userData["foto"]);
        } else {
          return HttpUtils.defaultResponse(message: "Error al subir la imagen");
        }
      }

      final url = Uri.parse("$endpoint/$uuid");
      log("url $url");
      final client = http.Client();
      final body = jsonEncode(userData);
      log("body $body");
      final response = await client.put(
        url,
        headers: requestHeaders,
        body: body,
      );
      log("\n${response.body}");
      client.close();

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> deleteUserComplete() async {
    log('\nDelete user API call');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final uuid = prefs.getString('uuid') ?? '';
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': 'en',
        'Authorization': token,
      };

      final url = Uri.parse("${ApiConstants.personaDeleteComplete}/$uuid");
      final client = http.Client();
      final response = await client.post(url, headers: requestHeaders);
      log("\n${response.body}");

      final responseJson = json.decode(utf8.decode(response.bodyBytes));

      client.close();

      return responseJson;
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> deleteUser() async {
    log('\nDelete user API call');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final uuid = prefs.getString('uuid') ?? '';
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': 'en',
        'Authorization': token,
      };

      final url = Uri.parse("${ApiConstants.personaDelete}/$uuid");
      final client = http.Client();
      final response = await client.post(url, headers: requestHeaders);
      log("\n${response.body}");

      final responseJson = json.decode(utf8.decode(response.bodyBytes));

      client.close();

      return responseJson;
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> resetPassword(
    Map<String, dynamic> resetData,
    String lang,
  ) async {
    log('\nUser reset password API call');
    try {
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': lang,
      };

      final url = Uri.parse(ApiConstants.personaResetPass);
      log("url $url");
      final client = http.Client();
      final body = jsonEncode(resetData);
      log("body $body");
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      log("\n${response.body}");
      client.close();
      final responseBody = json.decode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        responseBody['status'] = true;
      } else {
        responseBody['status'] = false;
      }

      return responseBody;
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> confirmResetPassword(
    Map<String, dynamic> confirmData,
    String lang,
  ) async {
    log('\nUser confirm reset password API call');
    try {
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': lang,
      };

      final url = Uri.parse(ApiConstants.personaConfirmCodePass);
      log("url $url");
      final client = http.Client();
      final body = jsonEncode(confirmData);
      log("body $body");
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      log("\n${response.body}");
      client.close();
      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> verifyEmail(
    Map<String, dynamic> verifyData,
    String lang,
  ) async {
    log('\nUser verify email API call');
    try {
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': lang,
      };

      final url = Uri.parse(ApiConstants.validateEmail);
      log("url $url");
      final client = http.Client();
      final body = jsonEncode(verifyData);
      log("body $body");
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      log("\n${response.body}");
      client.close();
      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> login(
    Map<String, dynamic> loginData,
    String lang,
  ) async {
    log('User login API call');
    try {
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': lang,
      };

      final url = Uri.parse(ApiConstants.loginUrl);
      log("url $url");
      final body = jsonEncode(loginData);
      log("body $body");
      final client = http.Client();
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      log(response.body);
      client.close();
      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }

  static Future<Map<String, dynamic>> register(
    Map<String, dynamic> registerData,
    String lang,
  ) async {
    log('\nUser register API call');
    try {
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
        'Accept-Language': lang,
      };

      final url = Uri.parse(ApiConstants.personasUrl);
      log("url $url");
      final client = http.Client();
      final body = jsonEncode(registerData);
      log("body $body");
      final response = await client.post(
        url,
        headers: requestHeaders,
        body: body,
      );
      log("\n${response.body}");
      client.close();

      return json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      log(e.toString());
      return HttpUtils.defaultResponse(e: e);
    }
  }
}
