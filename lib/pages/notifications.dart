import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';

import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/push.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/notification.dart';

/// In-app notification inbox. Reads the broadcast list from `GET /notifications`
/// and marks everything seen on open (there is no server read-state). Content is
/// server-driven text, so it renders horizontally/Cyrillic in both script modes.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<AppNotification>? _items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await service<ApiService>().notifications(limit: 50);
    if (!mounted) return;
    setState(() => _items = items);
    final maxId = items.isEmpty
        ? 0
        : items.map((e) => e.id).reduce((a, b) => a > b ? a : b);
    PushNotifications.markSeen(maxId);
  }

  String _ago(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return 'Дөнгөж сая';
    if (d.inMinutes < 60) return '${d.inMinutes} мин';
    if (d.inHours < 24) return '${d.inHours} цаг';
    if (d.inDays < 7) return '${d.inDays} хоног';
    String p(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}/${p(dt.month)}/${p(dt.day)}';
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      body: BackgroundImage(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const HeroIcon(HeroIcons.chevronLeft, size: 20),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Мэдэгдэл',
                      style: GoogleFonts.mulish(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items == null
                    ? const Center(child: CircularProgressIndicator())
                    : items.isEmpty
                        ? _empty()
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(20),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, i) => _tile(items[i]),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HeroIcon(HeroIcons.bell, size: 40, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              'Мэдэгдэл алга байна',
              style: GoogleFonts.mulish(
                color: Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(AppNotification n) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x339543f6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  n.title,
                  style: GoogleFonts.mulish(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _ago(n.createdAt),
                style: GoogleFonts.mulish(
                  color: Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (n.body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              n.body,
              style: GoogleFonts.mulish(
                color: Colors.white70,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
          if (n.imageUrl != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: n.imageUrl!,
                fit: BoxFit.cover,
                width: double.infinity,
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
