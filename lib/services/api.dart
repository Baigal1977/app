import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:karaoke/app.dart';
import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api/home.dart';
import 'package:karaoke/services/api/singers.dart';
import 'package:karaoke/services/entities/category.dart';
import 'package:karaoke/services/entities/song.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService with ApiHomeMixin, ApiSingerMixin {
  static String baseUrl = 'https://www.gerkaraoke.com/api/v1';

  ApiService() {
    if (MyApp.debug) {
      //baseUrl = 'https://535a-66-181-187-239.ngrok.io/api/v1';
    }
  }

  static Future<String?> get token => SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  Future<CategoryListResponse> categories() {
    return get('/categories').then((response) {
      return CategoryListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return CategoryListResponse();
    });
  }

  Future<SongListResponse> songs({int page = 1}) {
    return get('/songs?page=1').then((response) {
      return SongListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongListResponse();
    });
  }

  static Future<http.Response> get(String url) {
    info('GET: ${ApiService.baseUrl}$url');
    return http.get(
      Uri.parse('${ApiService.baseUrl}$url'),
      headers: {'accept': 'application/json'},
    );
  }
}
