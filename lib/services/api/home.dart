import 'dart:convert';

import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/home.dart';
import 'package:karaoke/services/entities/singer.dart';
import 'package:karaoke/services/entities/song.dart';
import 'package:karaoke/services/entities/type.dart';

mixin ApiHomeMixin {
  Future<HomeResponse> home() {
    return ApiService.get('').then((response) {
      return HomeResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return HomeResponse.fromJson({});
    });
  }

  Future<TypeListResponse> types() {
    return ApiService.get('/types').then((response) {
      return TypeListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return TypeListResponse.fromJson({});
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

  Future<SongListResponse> songs({int page = 1}) {
    return ApiService.get('/songs?page=$page').then((response) {
      return SongListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongListResponse();
    });
  }
}
