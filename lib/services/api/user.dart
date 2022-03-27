import 'package:http/http.dart';
import 'package:karaoke/services/api.dart';

mixin ApiUser {
  Future<Response> saveSong(int id) {
    return ApiService.post('/user/song/$id/save').then((response) {
      return response;
    });
  }

  Future<Response> login(String username, String password) {
    return ApiService.post('/login', body: {
      'username': username,
      'password': password,
    }).then((response) {
      return response;
    });
  }
}
