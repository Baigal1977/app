import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:karaoke/app.dart';
import 'package:karaoke/services/entities/category.dart';
import 'package:karaoke/services/entities/singer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  String baseUrl = 'https://www.gerkaraoke.com/api/v1';

  ApiService() {
    if (MyApp.debug) {
      baseUrl = 'https://f51c-64-119-19-215.ngrok.io/api/v1';
    }
  }

  Future<String?> get token => SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  Future<CategoryListEntity> categories() {
    return http.get(Uri.parse('$baseUrl/categories')).then((response) {
      return CategoryListEntity.fromJson(jsonDecode(response.body));
    });
  }

  Future<SingerListEntity> singers() {
    return http.get(Uri.parse('$baseUrl/singers')).then((response) {
      return SingerListEntity.fromJson(jsonDecode(response.body));
    });
  }
}
