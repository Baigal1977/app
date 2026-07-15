import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/connectivity.dart';
import 'package:gerkaraoke/helpers/downloads.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/home.dart';
import 'package:gerkaraoke/pages/karaoke.dart';

/// Boot destination when the device is offline AND the user was previously
/// logged in. It skips the (empty, network-backed) home tabs and shows only the
/// songs already downloaded to this device, playable with no connection. A
/// reconnect button re-probes the network and drops the user back into the
/// normal home once they're online.
class OfflineHomePage extends StatefulWidget {
  const OfflineHomePage({super.key});

  @override
  State<OfflineHomePage> createState() => _OfflineHomePageState();
}

class _OfflineHomePageState extends State<OfflineHomePage> {
  List<DownloadedSong>? _items;
  bool _reconnecting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await service<DownloadsService>().list();
    if (mounted) setState(() => _items = items);
  }

  Future<void> _reconnect() async {
    if (_reconnecting) return;
    setState(() => _reconnecting = true);

    final online = await Connectivity.isOnline();
    if (!mounted) return;

    if (online) {
      context.read<AppModel>().offline = false;
      replace(context, const HomePage());
      return;
    }

    setState(() => _reconnecting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Интернэт холболт алга байна.',
          style: TextStyle(fontFamily: 'Mulish'),
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  String? _s(dynamic a) {
    if (a == null) return null;
    if (a.toString().isEmpty) return null;
    return a.toString();
  }

  @override
  Widget build(BuildContext context) {
    final me = context.select((AppModel v) => v.me);
    final name = me == null
        ? null
        : (_s(me['name']) ?? _s(me['email']) ?? _s(me['phone']));
    final items = _items;

    return Scaffold(
      body: BackgroundImage(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _offlineBadge(),
                          const SizedBox(height: 12),
                          Text(
                            name == null ? 'Сайн уу!' : 'Сайн уу, $name',
                            style: GoogleFonts.mulish(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Татаж авсан дуунууд',
                            style: GoogleFonts.mulish(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _reconnectButton(),
                  ],
                ),
              ),
              Expanded(
                child: items == null
                    ? const Center(child: CircularProgressIndicator())
                    : items.isEmpty
                        ? _empty()
                        : ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, i) => _tile(items[i]),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _offlineBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x339543f6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HeroIcon(
            HeroIcons.wifi,
            size: 14,
            color: Color(0xffb98bff),
          ),
          const SizedBox(width: 6),
          Text(
            'Офлайн горим',
            style: GoogleFonts.mulish(
              color: const Color(0xffe9defb),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reconnectButton() {
    return GestureDetector(
      onTap: _reconnect,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x339543f6)),
        ),
        child: _reconnecting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xffb98bff),
                ),
              )
            : const HeroIcon(
                HeroIcons.arrowPath,
                size: 20,
                color: Color(0xffb98bff),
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
            const HeroIcon(
              HeroIcons.arrowDownTray,
              size: 40,
              color: Colors.white24,
            ),
            const SizedBox(height: 16),
            Text(
              'Татсан дуу алга',
              textAlign: TextAlign.center,
              style: GoogleFonts.mulish(
                color: Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Интернэттэй үедээ дуу татаж авбал энд офлайнаар сонсох боломжтой.',
              textAlign: TextAlign.center,
              style: GoogleFonts.mulish(
                color: Colors.white38,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(DownloadedSong d) {
    final song = d.song;
    return GestureDetector(
      onTap: () => push(context, KaraokePage(song.id)),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.download_done_rounded,
                color: Color(0xff9540ef), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.nameNew,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.mulish(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    song.singers.map((e) => e.name).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.mulish(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.play_arrow_rounded,
                color: Colors.white54, size: 26),
          ],
        ),
      ),
    );
  }
}
