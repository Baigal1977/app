/// One broadcast notification from `GET /notifications`. The backend has no
/// per-user read state, so "read/unread" is tracked locally by comparing [id]
/// against the highest id the user has already seen (see PushNotifications).
class AppNotification {
  final int id;
  final String title;
  final String body;
  final String? imageUrl;
  final Map<String, dynamic>? data;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
    this.data,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: (j['id'] as num?)?.toInt() ?? 0,
        title: j['title']?.toString() ?? '',
        body: j['body']?.toString() ?? '',
        imageUrl: (j['imageUrl']?.toString().isEmpty ?? true)
            ? null
            : j['imageUrl'].toString(),
        data: j['data'] is Map
            ? (j['data'] as Map).map((k, v) => MapEntry(k.toString(), v))
            : null,
        createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}
