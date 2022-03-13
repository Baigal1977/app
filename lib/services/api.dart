import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:karaoke/app.dart';
import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api/home.dart';
import 'package:karaoke/services/entities/category.dart';
import 'package:karaoke/services/entities/singer.dart';
import 'package:karaoke/services/entities/song.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService with ApiHomeMixin {
  static String baseUrl = 'https://www.gerkaraoke.com/api/v1';

  ApiService() {
    if (MyApp.debug) {
      baseUrl = 'https://a7be-66-181-187-239.ngrok.io/api/v1';
    }
  }

  static Future<String?> get token => SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  Future<CategoryListEntity> categories() {
    return get('/categories').then((response) {
      return CategoryListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return CategoryListEntity.empty();
    });
  }

  Future<SingerListEntity> singers({int page = 1}) {
    return get('/singers?page=$page').then((response) {
      info(response.body);
      return SingerListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SingerListEntity();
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
