import 'dart:convert';

import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:gerkaraoke/services/entities/home/product.dart';
import 'package:gerkaraoke/services/entities/home/style.dart';
import 'package:gerkaraoke/services/entities/home/style.dart';
import 'package:gerkaraoke/services/entities/type.dart';

mixin ApiHome {
  Future<HomeResponse> home() {
    return ApiService.get('').then((response) {
      return HomeResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      info(err);
      //trackError(err);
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

  Future<Map> faqs() {
    return ApiService.get('/faqs').then((response) {
      return jsonDecode(response.body) as Map;
    }).catchError((err) {
      trackError(err);
      return {};
    });
  }

  Future<ProductListResponse> products() {
    return ApiService.get('/products').then((response) {
      return ProductListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return ProductListResponse.fromJson({});
    });
  }

  Future<ProductListResponseData> productDetail(int id) {
    return ApiService.get('/products/$id').then((response) {
      return ProductListResponseData.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return ProductListResponseData.fromJson({});
    });
  }

  Future<StyleListResponse> styles() {
    return ApiService.get('/styles').then((response) {
      return StyleListResponse.fromJson(jsonDecode(response.body));
    }).catchError((err) {
      trackError(err);
      return StyleListResponse.fromJson({});
    });
  }
}
