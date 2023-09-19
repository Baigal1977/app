import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/cards/song.dart';
import 'package:gerkaraoke/components/new/song_item.dart';
import 'package:gerkaraoke/components/new/song_item_vertical.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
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
    final data = context.select((AppModel v) => v.songs);

    if (horizontal) {
      return SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 100,
          bottom: MediaQuery.of(context).padding.bottom,
          left: 26,
          right: 26,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            renderSlogan(),
            renderTitle('Сонгосон'),
            h26(),
            ...data.map((e) => NewSongItem(toParam(e))).toList()
          ],
        ),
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
                children: data.map((e) => NewSongItemVertical(toParam(e))).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  SongListResponseData toParam(SongDetailResponseData e) {
    return SongListResponseData(
      id: e.id,
      name: e.nameNew,
      nameScript: e.name,
      singers: e.singers
          .map((singerParam) => SongListSingerResponseData(
                id: singerParam.id,
                name: singerParam.name,
                nameScript: singerParam.nameScript,
                smallImageUrl: singerParam.smallImgUrl,
                songsCount: singerParam.songsCount,
              ))
          .toList(),
      viewCount: e.viewCount,
    );
  }

  AppModel _v(BuildContext context) => context.read<AppModel>();

  Widget _renderGrid(BuildContext context, List<SongDetailResponseData> data) {
    return Scrollbar(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 26,
            ),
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
}
