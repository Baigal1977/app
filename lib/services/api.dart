import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ApiService {
  String baseUrl = 'https://www.gerkaraoke.com/api/v1';

  Future<String?> get token => SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  Future<List<Map>> categories() {
    return http.get(Uri.parse('$baseUrl/categories')).then((response) {
      return jsonDecode(response.body);
    });
  }
}
