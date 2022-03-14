import 'dart:convert';

import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/home.dart';
import 'package:karaoke/services/entities/singer.dart';
import 'package:karaoke/services/entities/song_type.dart';

mixin ApiHomeMixin {
  Future<HomeResponse> home() {
    return ApiService.get('').then((response) {
      return HomeResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return HomeResponse.fromJson({});
    });
  }

  Future<SingerListResponse> singers({int page = 1}) {
    return ApiService.get('/singers?page=$page').then((response) {
      return SingerListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SingerListResponse.fromJson({});
    });
  }

  Future<SongTypeListResponse> songTypes() {
    return ApiService.get('/song-types').then((response) {
      return SongTypeListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongTypeListResponse.fromJson({});
    });
  }
}
