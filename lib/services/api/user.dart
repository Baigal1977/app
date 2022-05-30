import 'dart:convert';

import 'package:http/http.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';

mixin ApiUser {
  Future<Response> saveSong(int id) {
    return ApiService.token.then((token) {
      return ApiService.post('/user/song/$id/save', token: token).then((response) {
        return response;
      });
    });
  }

  Future<Response> login(String username, String password) {
    return ApiService.post(
      '/login',
      body: {
        'email': username,
        'password': password,
      },
    ).then((response) {
      if (response.statusCode == 200) {
        ApiService.saveToken(jsonDecode(response.body)['token']);
      }

      info(response.statusCode);
      info(response.body);
      return response;
    });
  }
}
