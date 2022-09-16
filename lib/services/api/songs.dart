import 'dart:convert';

import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';

mixin ApiSongs {
  Future<SongListResponse> songs({int page = 1, String query = ''}) {
    return ApiService.get('/songs?page=$page&query=$query').then((response) {
      return SongListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongListResponse();
    });
  }

  Future<SongDetailResponse> songDetail(int id) {
    return ApiService.get('/songs/$id').then((response) {
      info(jsonDecode(response.body));
      return SongDetailResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SongDetailResponse();
    });
  }

  playSong(int id) {
    ApiService.post('/song/$id/play');
  }
}
