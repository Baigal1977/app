import 'dart:convert';

import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/song/song.dart';
import 'package:karaoke/services/entities/song/song_detail.dart';

mixin ApiSongs {
  Future<SongListResponse> songs({int page = 1}) {
    return ApiService.get('/songs?page=$page').then((response) {
      return SongListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongListResponse();
    });
  }

  Future<SongDetailResponse> songDetail(int id) {
    return ApiService.get('/songs/$id').then((response) {
      return SongDetailResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongDetailResponse();
    });
  }
}
