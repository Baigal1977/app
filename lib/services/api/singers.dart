import 'dart:convert';

import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/singer/singer.dart';
import 'package:gerkaraoke/services/entities/singer/singer_detail.dart';

mixin ApiSingers {
  Future<SingerListResponse> singers({int page = 1, String? query}) {
    return ApiService.get('/singers?page=$page&query=$query').then((response) {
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
