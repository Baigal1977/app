import 'dart:convert';

import 'package:gerkaraoke/services/entities/user/saved.dart';
import 'package:http/http.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

mixin ApiUser {
  Future<Response> saveSong(int id) {
    return ApiService.token.then((token) {
      return ApiService.post('/user/song/$id/save', token: token).then((response) {
        return response;
      });
    });
  }

  Future<Response> removeSong(int id) {
    return ApiService.token.then((token) {
      return ApiService.post('/user/song/$id/remove', token: token).then((response) {
        return response;
      });
    });
  }

  Future<SavedSongListResponse> saved() {
    return ApiService.token.then((token) {
      return ApiService.get('/songs/user/saved', token: token).then((response) {
        info(response.body);
        return SavedSongListResponse.fromJson(jsonDecode(response.body));
      });
    });
  }

  Future<Map<String, dynamic>> me() {
    return ApiService.token.then((token) {
      return ApiService.get('/user/me', token: token).then((response) {
        SharedPreferences.getInstance().then((value) => value.setString('user', response.body));
        return jsonDecode(response.body);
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
