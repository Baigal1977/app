import 'dart:convert';

import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/singer.dart';

mixin ApiSingerMixin {
  Future<SingerListEntity> singers({int page = 1}) {
    return ApiService.get('/singers?page=$page').then((response) {
      return SingerListEntity.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return SingerListEntity();
    });
  }
}
