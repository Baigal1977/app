import 'package:http/http.dart';
import 'package:karaoke/services/api.dart';

mixin ApiUser {
  Future<Response> saveSong(int id) {
    return ApiService.post('/user/song/$id/save').then((response) {
      return response;
    });
  }
}
