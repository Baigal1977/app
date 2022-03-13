import 'dart:convert';

import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/home.dart';

mixin ApiHomeMixin {
  Future<HomeResponse> home() {
    return ApiService.get('').then((response) {
      info(response.body);
      return HomeResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return HomeResponse.fromJson({});
    });
  }
}
