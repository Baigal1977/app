import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/payment_guard.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/pages/user/queue.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

/// Persistent bottom mini-player / queue indicator.
///
/// Shown on every primary screen when the queue is non-empty. Mirrors the
/// pattern used by Spotify / Apple Music / Smule: the queue is always one tap
/// away from the bottom of the screen instead of buried in the top-right corner
/// (which is hard to reach one-handed).
///
/// - Tap the bar body → goto the karaoke page for the current song.
/// - Tap the queue icon → open the full QueuePage.
/// - Hidden entirely when there are no songs queued.
class QueueBar extends StatelessWidget {
  const QueueBar({super.key});

  @override
  Widget build(BuildContext context) {
    final songs = context.select((AppModel v) => v.songs);
    if (songs.isEmpty) return const SizedBox.shrink();

    final currentSongId = context.select((AppModel v) => v.currentSongId);
    final current = context.select((AppModel v) => v.currentSong);

    final song = current ??
        (songs.isNotEmpty
            ? (currentSongId > 0
                ? songs.firstWhere(
                    (s) => s.id == currentSongId,
                    orElse: () => songs.first,
                  )
                : songs.first)
            : null);
    if (song == null) return const SizedBox.shrink();

    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    // Serializer inversion: `name` = Traditional (falls back to Cyrillic),
    // `nameNew` = Cyrillic — so bichig mode reads `name`.
    final title = horizontal
        ? (song.nameNew.isNotEmpty ? song.nameNew : song.name)
        : (song.name.isNotEmpty ? song.name : song.nameNew);
    final artistName = song.singers.isNotEmpty
        ? (horizontal
            ? (song.singers.first.name.isNotEmpty
                ? song.singers.first.name
                : song.singers.first.nameScript)
            : (song.singers.first.nameScript.isNotEmpty
                ? song.singers.first.nameScript
                : song.singers.first.name))
        : '';
    final coverUrl = song.singers.isNotEmpty
        ? song.singers.first.smallImgUrl
        : null;
    final queueCount = songs.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xff1a1530).withOpacity(0.95),
          child: InkWell(
            onTap: () => _openPlayer(context, song.id),
            borderRadius: BorderRadius.circular(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: coverUrl != null && coverUrl.isNotEmpty
                              ? Image.network(
                                  coverUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _placeholder(),
                                )
                              : _placeholder(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: horizontal
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Mulish',
                                      color: Color(0xfff2f4f7),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (artistName.isNotEmpty)
                                    Text(
                                      artistName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Mulish',
                                        color: Color(0xaaf2f4f7),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                ],
                              )
                            // Bichig mode: vertical MongolText columns; the
                            // fixed height makes the whole bar taller.
                            : SizedBox(
                                height: 96,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // maxLines 2: a Cyrillic-fallback title is
                                    // one unbreakable rotated run — with a
                                    // single column it collapses to just "…".
                                    MongolText(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily:
                                            'ClassicalMongolianDashitseden',
                                        color: Color(0xfff2f4f7),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    if (artistName.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      MongolText(
                                        artistName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily:
                                              'ClassicalMongolianDashitseden',
                                          color: Color(0xaaf2f4f7),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      _queueButton(context, queueCount),
                    ],
                  ),
                ),
                _ProgressLine(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xff2a2150),
      child: const Icon(
        Icons.music_note,
        color: Color(0xaaffffff),
        size: 24,
      ),
    );
  }

  Widget _queueButton(BuildContext context, int count) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => push(context, const QueuePage()),
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xff9543f6).withOpacity(0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.queue_music,
                color: Color(0xffffffff),
                size: 22,
              ),
            ),
            if (count > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xff9543f6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xff1a1530),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      fontFamily: 'Mulish',
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openPlayer(BuildContext context, int songId) {
    final handler = service<AudioPlayerHandler>();
    final id = handler.currentSongId > 0 ? handler.currentSongId : songId;
    ensureCanPlay(context, () => push(context, KaraokePage(id)));
  }
}

class _ProgressLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final handler = service<AudioPlayerHandler>();
    return StreamBuilder<Duration>(
      stream: handler.player().positionStream,
      builder: (context, posSnap) {
        final pos = posSnap.data?.inMilliseconds ?? 0;
        return StreamBuilder<Duration?>(
          stream: handler.player().durationStream,
          builder: (context, durSnap) {
            final dur = durSnap.data?.inMilliseconds ?? 0;
            final ratio = dur > 0 ? (pos / dur).clamp(0.0, 1.0) : 0.0;
            return SizedBox(
              height: 2,
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: const Color(0x22ffffff),
                valueColor:
                    const AlwaysStoppedAnimation(Color(0xfff5d427)),
              ),
            );
          },
        );
      },
    );
  }
}
