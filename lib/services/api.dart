import 'dart:convert';

import 'package:gerkaraoke/services/api/payment.dart';
import 'package:http/http.dart' as http;
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api/home.dart';
import 'package:gerkaraoke/services/api/notifications.dart';
import 'package:gerkaraoke/services/api/singers.dart';
import 'package:gerkaraoke/services/api/songs.dart';
import 'package:gerkaraoke/services/api/types.dart';
import 'package:gerkaraoke/services/api/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService
    with
        ApiHome,
        ApiTypes,
        ApiSingers,
        ApiSongs,
        ApiUser,
        ApiPayment,
        ApiNotifications {
  static String baseUrl = 'https://karaokemn-production.up.railway.app/api/v1';

  /// Active script mode. When 'traditional', GET requests get `script=traditional`
  /// appended so the catalog hides songs/singers that only have Cyrillic content
  /// (would otherwise render as Cyrillic-rotated-vertical in Mongol-bichig mode).
  /// Toggled from AppModel.direction setter.
  static String? script;

  /// Invoked when an AUTHENTICATED request (one that carried a token) comes back
  /// 401 — the saved token is expired/invalid. AppModel wires this to drop the
  /// session so the UI returns to the logged-out state and the user can sign in
  /// again. Offline failures are SocketExceptions, not 401s, so this never fires
  /// just because the network is down.
  static void Function()? onUnauthorized;

  static void _checkAuth(String? token, int statusCode) {
    if (token != null && statusCode == 401) onUnauthorized?.call();
  }

  ApiService() {
    if (MyApp.debug) {
      // baseUrl = 'http://10.0.2.2:3001/api/v1'; // Android emulator → host
    }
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

    // Append script=traditional so the API filters out Cyrillic-only rows
    // when the user is in Mongol-bichig mode. Detail endpoints honor it too
    // (artist detail's embedded song list).
    final finalUrl = ApiService.script == null
        ? url
        : (url.contains('?') ? '$url&script=${ApiService.script}' : '$url?script=${ApiService.script}');

    return http.get(
      Uri.parse('${ApiService.baseUrl}$finalUrl'),
      headers: defaultHeaders,
    ).then((res) {
      _checkAuth(token, res.statusCode);
      return res;
    });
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

    // Same auto-append as GET: lets the backend route by script (Bichig users
    // hit the WeChat provider on POST /orders, etc.) without any per-call
    // wiring.
    final finalUrl = ApiService.script == null
        ? url
        : (url.contains('?')
            ? '$url&script=${ApiService.script}'
            : '$url?script=${ApiService.script}');

    return http.post(
      Uri.parse('${ApiService.baseUrl}$finalUrl'),
      headers: defaultHeaders,
      // Body-less POSTs (save/remove/play/view) must still send a valid JSON
      // object — `jsonEncode(null)` produces the string "null", which the
      // server's strict JSON body-parser rejects with 400.
      body: jsonEncode(body ?? {}),
    ).then((res) {
      _checkAuth(token, res.statusCode);
      return res;
    });
  }
}
