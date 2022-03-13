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
      //baseUrl = 'https://e582-192-82-71-119.ngrok.io/api/v1';
    }
  }

  static Future<String?> get token =>
      SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  Future<CategoryListEntity> categories() {
    return get('/categories').then((response) {
      return CategoryListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return CategoryListEntity.empty();
    });
  }

  Future<SongListEntity> songs({int page = 1}) {
    return get('/songs?page=1').then((response) {
      return SongListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongListEntity.empty();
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
