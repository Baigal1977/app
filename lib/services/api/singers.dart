import 'dart:convert';

import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/singer/singer.dart';
import 'package:karaoke/services/entities/singer/singer_detail.dart';

mixin ApiSingers {
  Future<SingerListResponse> singers({int page = 1}) {
    return ApiService.get('/singers?page=$page').then((response) {
      return SingerListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SingerListResponse.fromJson({});
    });
  }

  Future<SingerDetailResponse> singerDetail(int id) {
    return ApiService.get('/singers/$id').then((response) {
      return SingerDetailResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SingerDetailResponse.fromJson({});
    });
  }
}
