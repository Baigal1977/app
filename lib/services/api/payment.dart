import 'dart:convert';

import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';

mixin ApiPayment {
  Future<List<Map<String, dynamic>>> plans() {
    return ApiService.get('/plans').then((response) {
      info(response.body);
      return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
    }).catchError((err) {
      trackError(err);
      return <Map<String, dynamic>>[];
    });
  }

  Future<List<Map<String, dynamic>>> orders() {
    return ApiService.token.then((token) {
      return ApiService.get('/orders', token: token).then((response) {
        info(response.body);
        return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
      }).catchError((err) {
        trackError(err);
        return <Map<String, dynamic>>[];
      });
    });
  }

  Future<Map<String, dynamic>?> createOrder(int planId, {String? promo}) {
    return ApiService.token.then((token) {
      return ApiService.post(
        '/orders',
        body: {
          'plan_id': planId,
          // The API applies the discount from `promo` (CreateOrderDto.promo).
          // Without this the entered code was dropped and full price charged.
          if (promo != null && promo.isNotEmpty) 'promo': promo,
        },
        token: token,
      ).then((response) {
        info(response.statusCode);
        info(response.body);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          return null;
        }
        final decoded = jsonDecode(response.body);
        return decoded is Map<String, dynamic> ? decoded : null;
      }).catchError((err) {
        trackError(err);
        return null;
      });
    });
  }

  Future<Map<String, dynamic>?> checkOrder(int id) {
    return ApiService.token.then((token) {
      return ApiService.get('/orders/$id', token: token).then((response) {
        info(response.statusCode);
        info(response.body);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          return null;
        }
        final decoded = jsonDecode(response.body);
        return decoded is Map<String, dynamic> ? decoded : null;
      }).catchError((err) {
        trackError(err);
        return null;
      });
    });
  }
}
