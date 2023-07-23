import 'dart:convert';

import 'package:gerkaraoke/services/api/payment.dart';
import 'package:http/http.dart' as http;
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api/home.dart';
import 'package:gerkaraoke/services/api/singers.dart';
import 'package:gerkaraoke/services/api/songs.dart';
import 'package:gerkaraoke/services/api/types.dart';
import 'package:gerkaraoke/services/api/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService with ApiHome, ApiTypes, ApiSingers, ApiSongs, ApiUser, ApiPayment {
  static String baseUrl = 'https://www.gerkaraoke.com/api/v1';

  ApiService() {
    if (MyApp.debug) {
      // baseUrl = 'https://4444-150-129-140-43.ngrok-free.app';
    }

    // baseUrl = 'https://4444-150-129-140-43.ngrok-free.app/api/v1';
  }

  static Future<String?> get token => SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  static Future<Map<String, dynamic>?> get user {
    return SharedPreferences.getInstance().then((prefs) {
      if (!prefs.containsKey('user')) return null;
      return jsonDecode(prefs.getString('user') ?? '{}');
    });
  }

  static Future<bool> saveToken(String e) {
    return SharedPreferences.getInstance().then((value) => value.setString('token', e));
  }

  static void logout() {
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove('token');
      prefs.remove('user');
    });
  }

  static Future<http.Response> get(String url, {String? token}) {
    final defaultHeaders = {
      'accept': 'application/json',
      'content-type': 'application/json; charset=UTF-8',
    };

    if (token != null) {
      defaultHeaders['authorization'] = 'Bearer $token';
      info('GET: ${ApiService.baseUrl}$url $token');
    } else {
      info('GET: ${ApiService.baseUrl}$url');
    }

    return http.get(
      Uri.parse('${ApiService.baseUrl}$url'),
      headers: defaultHeaders,
    );
  }

  static Future<http.Response> post(String url, {Map? body, String? token}) {
    final defaultHeaders = {
      'accept': 'application/json',
      'content-type': 'application/json; charset=UTF-8',
    };

    if (token != null) {
      defaultHeaders['authorization'] = 'Bearer $token';
      info('POST: ${ApiService.baseUrl}$url $token');
    } else {
      info('POST: ${ApiService.baseUrl}$url');
    }

    return http.post(
      Uri.parse('${ApiService.baseUrl}$url'),
      headers: defaultHeaders,
      body: jsonEncode(body),
    );
  }
}
