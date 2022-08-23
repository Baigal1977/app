import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/cards/song.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:provider/provider.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppModel>(
      builder: (context, _, child) {
        return Scaffold(
          appBar: AppBar(),
          body: _renderBody(context),
          //floatingActionButton: _renderFloatingActionButton(context),
        );
      },
    );
  }

  Widget _renderBody(BuildContext context) {
    final items = context.select((AppModel v) => v.songs);
    if (items.isEmpty) return const EmptyState('Мэдээлэл олдсонгүй');

    return _renderGrid(context, items);
  }

  AppModel _v(BuildContext context) => context.read<AppModel>();

  Widget _renderGrid(BuildContext context, List<SongDetailResponseData> data) {
    return Scrollbar(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: constraints.maxHeight / 2,
              mainAxisExtent: constraints.maxWidth / 5,
              childAspectRatio: 1,
            ),
            itemCount: data.length,
            itemBuilder: (context, index) => SongListItemView(
              index: index + 1,
              id: data[index].id,
              imageUrl: data[index].singers.first.smallImgUrl,
              name: data[index].name,
            ),
          );
        },
      ),
    );
  }

  Widget? _renderFloatingActionButton(BuildContext context) {
    final currentSongId = context.select((AppModel v) => v.currentSongId);
    if (currentSongId <= 0) return null;

    return FloatingActionButton(
      onPressed: () => push(context, KaraokePage(currentSongId)),
      child: Icon(context.select((AppModel v) => v.queuePlaying ? Icons.play_arrow : Icons.play_arrow)),
    );
  }
}
