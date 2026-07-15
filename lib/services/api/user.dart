import 'dart:convert';

import 'package:gerkaraoke/services/entities/user/saved.dart';
import 'package:http/http.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

mixin ApiUser {
  Future<Response> saveSong(int id) {
    return ApiService.token.then((token) {
      return ApiService.post('/user/song/$id/save', token: token)
          .then((response) {
        return response;
      });
    });
  }

  Future<Response> removeSong(int id) {
    return ApiService.token.then((token) {
      return ApiService.post('/user/song/$id/remove', token: token)
          .then((response) {
        return response;
      });
    });
  }

  Future<SavedSongListResponse> saved() {
    return ApiService.token.then((token) {
      return ApiService.get('/songs/user/saved', token: token).then((response) {
        if (response.statusCode != 200) return SavedSongListResponse();
        return SavedSongListResponse.fromJson(jsonDecode(response.body));
      });
    }).catchError((err) {
      // Offline (SocketException) → no saved list. Don't reject.
      trackError(err);
      return SavedSongListResponse();
    });
  }

  Future<Map<String, dynamic>?> me() {
    return ApiService.token.then((token) {
      return ApiService.get('/user/me', token: token).then((response) {
        if (response.statusCode != 200) {
          return null;
        }

        SharedPreferences.getInstance()
            .then((value) => value.setString('user', response.body));
        return jsonDecode(response.body) as Map<String, dynamic>?;
      });
    }).catchError((err) {
      // Offline (SocketException) → treat as "couldn't refresh". Callers keep
      // the cached account instead of logging the user out.
      trackError(err);
      return null;
    });
  }

  Future<Response> login(String username, String password) {
    return ApiService.post(
      '/login',
      body: {
        'identifier': username,
        'password': password,
      },
    ).then((response) async {
      if (response.statusCode == 200) {
        await ApiService.saveToken(jsonDecode(response.body)['token']);
      }

      info(response.statusCode);
      info(response.body);
      return response;
    });
  }

  Future<Response> sendResetLink(String identifier) {
    return ApiService.post(
      '/forgot-password',
      body: {
        'identifier': identifier,
      },
    ).then((response) async {
      info(response.statusCode);
      info(response.body);
      return response;
    });
  }

  Future<Response> reset(
    String identifier,
    String token,
    String password,
    String passwordConfirm,
  ) {
    return ApiService.post(
      '/reset-password',
      body: {
        'identifier': identifier,
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirm,
      },
    ).then((response) async {
      info(response.statusCode);
      info(response.body);
      return response;
    });
  }

  Future<Response> register(String name, String email, String password) {
    return ApiService.post(
      '/register',
      body: {
        if (name.isNotEmpty) 'name': name,
        'identifier': email,
        if (password.isNotEmpty) 'password': password,
      },
    ).then((response) async {
      info(response.statusCode);
      info(response.body);
      return response;
    });
  }

  Future<Response> promo(String code) {
    return ApiService.token.then((token) {
      return ApiService.post(
        '/promo',
        token: token,
        body: {'code': code},
      ).then((response) async {
        info(response.statusCode);
        info(response.body);
        return response;
      });
    });
  }
}
