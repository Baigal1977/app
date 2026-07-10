import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/song_item_vertical.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/payment_guard.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppModel>(
      builder: (context, _, child) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 26,
                left: 26,
                right: 26,
              ),
              child: Row(
                children: [
                  renderLeading(context),
                ],
              ),
            ),
          ),
          body: BackgroundImage(
            child: _renderList(context),
          ),
        );
      },
    );
  }

  Widget _renderList(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    // Same trap as queue_bar.dart: the queue list is mutated in place, so
    // selecting the instance never rebuilds — subscribe to an id signature.
    context.select((AppModel v) => v.songs.map((s) => s.id).join(','));
    final data = context.read<AppModel>().songs;

    if (horizontal) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 100,
              left: 26,
              right: 26,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                renderSlogan(),
                renderTitle('Сонгосон'),
              ],
            ),
          ),
          h26(),
          Expanded(
            child: _renderReorderable(context, data),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Scrollbar(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 100,
                bottom: MediaQuery.of(context).padding.bottom,
              ),
              child: Wrap(
                runSpacing: 20,
                children: data
                    .map((e) => NewSongItemVertical(
                          _toListShape(e),
                          onRemove: () =>
                              context.read<AppModel>().removeById(e.id),
                        ))
                    .toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderReorderable(
    BuildContext context,
    List<SongDetailResponseData> data,
  ) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 26),
        child: Text(
          'Жагсаалт хоосон байна.',
          style: TextStyle(
            color: Color(0xaaffffff),
            fontFamily: 'Mulish',
            fontSize: 14,
          ),
        ),
      );
    }

    return ReorderableListView.builder(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      buildDefaultDragHandles: false,
      itemCount: data.length,
      onReorder: (oldIndex, newIndex) =>
          context.read<AppModel>().reorder(oldIndex, newIndex),
      proxyDecorator: (child, _, animation) {
        return Material(
          color: Colors.transparent,
          elevation: 8,
          shadowColor: Colors.black54,
          borderRadius: BorderRadius.circular(20),
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final song = data[index];
        return _QueueItem(
          key: ValueKey(song.id),
          song: song,
          index: index,
        );
      },
    );
  }

  SongListResponseData _toListShape(SongDetailResponseData e) {
    return SongListResponseData(
      id: e.id,
      name: e.nameNew,
      nameScript: e.name,
      singers: e.singers
          .map((s) => SongListSingerResponseData(
                id: s.id,
                name: s.name,
                nameScript: s.nameScript,
                smallImageUrl: s.smallImgUrl,
                songsCount: s.songsCount,
              ))
          .toList(),
      viewCount: e.viewCount,
    );
  }
}

class _QueueItem extends StatelessWidget {
  const _QueueItem({
    required Key key,
    required this.song,
    required this.index,
  }) : super(key: key);

  final SongDetailResponseData song;
  final int index;

  @override
  Widget build(BuildContext context) {
    final singerName = song.singers.isNotEmpty
        ? song.singers.map((e) => e.name).join(', ')
        : '—';
    final coverUrl = song.singers.isNotEmpty
        ? song.singers.first.smallImgUrl
        : '';

    return Dismissible(
      key: ValueKey('dismiss-${song.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: const Color(0xffb91c1c),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Хасах',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Mulish',
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) {
        context.read<AppModel>().removeById(song.id);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.drag_indicator,
                  color: Color(0x88ffffff),
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                  width: 1.5,
                ),
              ),
              child: ClipOval(
                child: coverUrl.isEmpty
                    ? const Icon(Icons.person, color: Color(0x66ffffff))
                    : CachedNetworkImage(
                        imageUrl: coverUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.person,
                          color: Color(0x66ffffff),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    singerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.mulish(
                      color: const Color(0xfff2f4f7),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    song.nameNew.isNotEmpty ? song.nameNew : song.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.mulish(
                      color: const Color(0xccf2f4f7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => ensureCanPlay(
                context,
                () => push(context, KaraokePage(song.id)),
              ),
              icon: const HeroIcon(
                HeroIcons.play,
                color: Colors.white,
                size: 22,
              ),
              tooltip: 'Тоглуулах',
            ),
            // Visible remove button — the swipe-to-delete gesture alone is
            // not discoverable enough (user report).
            IconButton(
              onPressed: () => context.read<AppModel>().removeById(song.id),
              icon: const HeroIcon(
                HeroIcons.trash,
                color: Color(0x99ffffff),
                size: 20,
              ),
              tooltip: 'Хасах',
            ),
          ],
        ),
      ),
    );
  }
}
