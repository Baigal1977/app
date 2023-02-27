import 'dart:convert';

import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/services/entities/type.dart';

mixin ApiTypes {
  Future<TypeListResponse> types() {
    return ApiService.get('/types').then((response) {
      return TypeListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return TypeListResponse.fromJson({});
    });
  }

  Future<SongListResponse> typeDetail(int id, {String query = '', int page = 1}) {
    return ApiService.get('/types/$id?q=$query&page=$page').then((response) {
      return SongListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongListResponse.fromJson({});
    });
  }
}
