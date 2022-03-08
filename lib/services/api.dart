import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:karaoke/app.dart';
import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/entities/category.dart';
import 'package:karaoke/services/entities/singer.dart';
import 'package:karaoke/services/entities/song.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  String baseUrl = 'https://www.gerkaraoke.com/api/v1';

  ApiService() {
    if (MyApp.debug) {
      //baseUrl = 'https://fd0a-64-119-19-215.ngrok.io/api/v1';
    }
  }

  Future<String?> get token => SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  Future<CategoryListEntity> categories() {
    return _get('/categories').then((response) {
      return CategoryListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return CategoryListEntity.empty();
    });
  }

  Future<SingerListEntity> singers({int page = 1}) {
    return _get('/singers?page=$page').then((response) {
      info(response.body);
      return SingerListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SingerListEntity();
    });
  }

  Future<SongListEntity> songs({int page = 1}) {
    return _get('/songs?page=1').then((response) {
      return SongListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongListEntity.empty();
    });
  }

  Future<http.Response> _get(String url) {
    info('GET: $baseUrl$url');
    return http.get(
      Uri.parse('$baseUrl$url'),
      headers: {'accept': 'application/json'},
    );
  }
}
