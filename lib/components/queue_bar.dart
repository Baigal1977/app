import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/payment_guard.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/pages/user/queue.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

/// Persistent mini-player / queue indicator.
///
/// Cyrillic (horizontal) mode: [QueueBar], a full-width bar above the bottom
/// nav — the Spotify / Apple Music pattern. Mongol-bichig (vertical) mode:
/// [QueueBarVertical], a compact vertical pill anchored bottom-right (shown
/// through the Scaffold FAB slot) so the bar follows the vertical-script
/// layout instead of forcing a horizontal strip.
///
/// - Tap the bar/pill body → goto the karaoke page for the current song.
/// - Tap the queue icon → open the full QueuePage.
/// - Hidden entirely when there are no songs queued.
class QueueBar extends StatelessWidget {
  const QueueBar({super.key});

  @override
  Widget build(BuildContext context) {
    final song = _currentQueueSong(context);
    if (song == null) return const SizedBox.shrink();

    final queueCount = context.select((AppModel v) => v.songs.length);

    final title = song.nameNew.isNotEmpty ? song.nameNew : song.name;
    final artistName = song.singers.isNotEmpty
        ? (song.singers.first.name.isNotEmpty
            ? song.singers.first.name
            : song.singers.first.nameScript)
        : '';
    final coverUrl = song.singers.isNotEmpty
        ? song.singers.first.smallImgUrl
        : null;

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
                      _cover(coverUrl, 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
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
                        ),
                      ),
                      const SizedBox(width: 8),
                      _queueButton(context, queueCount),
                    ],
                  ),
                ),
                const _ProgressLine(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bichig-mode mini-player: compact vertical pill for the Scaffold FAB slot
/// (bottom-right, floats above the bottom nav). Vertical MongolText, vertical
/// progress line along the left edge.
class QueueBarVertical extends StatelessWidget {
  const QueueBarVertical({super.key});

  @override
  Widget build(BuildContext context) {
    final song = _currentQueueSong(context);
    if (song == null) return const SizedBox.shrink();

    final queueCount = context.select((AppModel v) => v.songs.length);

    // Serializer inversion: `name` = Traditional (falls back to Cyrillic),
    // `nameNew` = Cyrillic — bichig mode reads `name`.
    final title = song.name.isNotEmpty ? song.name : song.nameNew;
    final artistName = song.singers.isNotEmpty
        ? (song.singers.first.nameScript.isNotEmpty
            ? song.singers.first.nameScript
            : song.singers.first.name)
        : '';
    final coverUrl = song.singers.isNotEmpty
        ? song.singers.first.smallImgUrl
        : null;

    // Keep the pill narrow: real bichig text wraps between words, so one
    // column suffices; only a Cyrillic fallback (one unbreakable rotated run)
    // still needs the 2-column escape hatch to avoid collapsing to a bare
    // ellipsis.
    final titleLines = _isBichig(title) ? 1 : 2;
    final artistLines = _isBichig(artistName) ? 1 : 2;

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      color: const Color(0xff1a1530).withOpacity(0.95),
      child: InkWell(
        onTap: () => _openPlayer(context, song.id),
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _cover(coverUrl, 44),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 132,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MongolText(
                          title,
                          maxLines: titleLines,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'ClassicalMongolianDashitseden',
                            color: Color(0xfff2f4f7),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (artistName.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          MongolText(
                            artistName,
                            maxLines: artistLines,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'ClassicalMongolianDashitseden',
                              color: Color(0xaaf2f4f7),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _queueButton(context, queueCount),
                ],
              ),
            ),
            // Vertical progress along the left edge — playback "flows down"
            // like the script does.
            const Positioned(
              left: 0,
              top: 12,
              bottom: 12,
              child: _ProgressLineVertical(),
            ),
          ],
        ),
      ),
    );
  }
}

/// True when [s] contains at least one Mongolian-Bichig code point
/// (U+1800–U+18AF), i.e. it is real vertical-script text rather than a
/// Cyrillic fallback.
bool _isBichig(String s) =>
    s.runes.any((r) => r >= 0x1800 && r <= 0x18AF);

/// Current song shown in the mini-player: the playing song when set, else the
/// first queued one. Null when the queue is empty and nothing is playing.
SongDetailResponseData? _currentQueueSong(BuildContext context) {
  // NB: never `select((v) => v.songs)` — AppModel mutates the queue in place
  // (add/remove/reorder), so the list instance keeps its identity and the
  // subscription never fires: queueing a song left the bar hidden until some
  // unrelated rebuild. Subscribe to an id signature that actually changes.
  context.select((AppModel v) => v.songs.map((s) => s.id).join(','));
  final currentSongId = context.select((AppModel v) => v.currentSongId);
  final current = context.select((AppModel v) => v.currentSong);

  final songs = context.read<AppModel>().songs;

  // Empty queue: still surface the actively-playing song, mirroring the
  // now-playing card in lifecycle.dart (which home suppresses in favor of
  // this bar). Gate on currentSongId — stop() zeroes the id but leaves
  // currentSong set, and a stopped song shouldn't keep the bar alive.
  if (songs.isEmpty) {
    return currentSongId > 0 ? current : null;
  }

  return current ??
      (currentSongId > 0
          ? songs.firstWhere(
              (s) => s.id == currentSongId,
              orElse: () => songs.first,
            )
          : songs.first);
}

Widget _cover(String? url, double size) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(
      width: size,
      height: size,
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          : _placeholder(),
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
      onTap: () => push(
        MyApp.navigatorKey.currentContext ?? context,
        const QueuePage(),
      ),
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
  // The bichig pill may be mounted above the Navigator (MaterialApp.builder
  // slot in lifecycle.dart), so resolve navigation via the app navigator.
  final navContext = MyApp.navigatorKey.currentContext ?? context;
  ensureCanPlay(navContext, () => push(navContext, KaraokePage(id)));
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: _progressIndicator(),
    );
  }
}

class _ProgressLineVertical extends StatelessWidget {
  const _ProgressLineVertical();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 3,
      child: RotatedBox(
        quarterTurns: 1,
        child: _progressIndicator(),
      ),
    );
  }
}

Widget _progressIndicator() {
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
          return LinearProgressIndicator(
            value: ratio,
            backgroundColor: const Color(0x22ffffff),
            valueColor: const AlwaysStoppedAnimation(Color(0xfff5d427)),
          );
        },
      );
    },
  );
}
