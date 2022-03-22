import 'package:http/http.dart' as http;
import 'package:karaoke/app.dart';
import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api/home.dart';
import 'package:karaoke/services/api/singers.dart';
import 'package:karaoke/services/api/songs.dart';
import 'package:karaoke/services/api/types.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService with ApiHome, ApiTypes, ApiSingers, ApiSongs {
  static String baseUrl = 'https://www.gerkaraoke.com/api/v1';

  ApiService() {
    if (MyApp.debug) {
      //baseUrl = 'https://0837-192-82-71-193.ngrok.io/api/v1';
    }
  }

  static Future<String?> get token => SharedPreferences.getInstance().then((prefs) => prefs.getString('token'));

  static Future<http.Response> get(String url) {
    info('GET: ${ApiService.baseUrl}$url');
    return http.get(
      Uri.parse('${ApiService.baseUrl}$url'),
      headers: {'accept': 'application/json'},
    );
  }
}
