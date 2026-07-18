import 'dart:convert';

import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/notification.dart';

mixin ApiNotifications {
  /// Register (upsert) this device's FCM token so the backend can push to it.
  /// Unauthenticated per the backend contract (`POST /user/device-token`).
  Future<void> registerDeviceToken(String token, String platform) async {
    try {
      await ApiService.post(
        '/user/device-token',
        body: {'token': token, 'platform': platform},
      );
    } catch (err) {
      trackError(err);
    }
  }

  /// The broadcast notification list for the in-app inbox
  /// (`GET /notifications?limit=N`). Newest first, empty on any failure.
  Future<List<AppNotification>> notifications({int limit = 50}) async {
    try {
      final res = await ApiService.get('/notifications?limit=$limit');
      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body);
      final data = decoded is Map ? decoded['data'] : null;
      if (data is! List) return [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(AppNotification.fromJson)
          .toList();
    } catch (err) {
      trackError(err);
      return [];
    }
  }
}
