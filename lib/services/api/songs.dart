import 'dart:convert';

import 'package:http/http.dart';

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

  /// Fire after ≥30s of contiguous playback. Backend dedupes within a
  /// 5-minute window per (songId, identity), so retries / re-mounts are safe.
  /// Fire-and-forget: swallow offline errors so they don't surface as
  /// unhandled future rejections.
  void playSong(int id) {
    ApiService.post('/song/$id/play').catchError((err) {
      trackError(err);
      return Response('', 599);
    });
  }

  /// Fire when the song detail screen mounts. Backend dedupes within the
  /// same 5-minute window per (songId, identity).
  void viewSong(int id) {
    ApiService.post('/song/$id/view').catchError((err) {
      trackError(err);
      return Response('', 599);
    });
  }
}
