import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/song_item.dart';
import 'package:gerkaraoke/components/new/song_item_vertical.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  final controller = ScrollController();
}

class HomeTabSavedView extends StatelessWidget {
  const HomeTabSavedView({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => Consumer<AppModel>(
        builder: (context, model, _) => BackgroundImage(
          child: _renderBody(context),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20 + MediaQuery.of(context).padding.top,
          bottom: 20 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            renderSlogan(),
            h6(),
            renderTitle('Таалагдсан дуу'),
            h36(),
            _renderGrid(context),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: 28 + MediaQuery.of(context).padding.top,
                bottom: 28 + MediaQuery.of(context).padding.bottom,
              ),
              child: _renderGrid(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderGrid(BuildContext context) {
    final savedItems = context.select((AppModel v) => v.savedItems);
    if (savedItems == null) return const Loading(key: ValueKey(0));
    if (savedItems.data.isEmpty) return const EmptyState('Мэдээлэл олдсонгүй');

    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (horizontal) {
      return Column(
        children: savedItems.data
            .map((e) => NewSongItem(SongListResponseData(
                  id: e.id,
                  name: e.name,
                  nameScript: e.nameScript,
                  singers: e.singers,
                  viewCount: e.viewCount,
                )))
            .toList(),
      );
    }

    return Wrap(
      runSpacing: 20,
      children: savedItems.data
          .map((e) => NewSongItemVertical(SongListResponseData(
                id: e.id,
                name: e.name,
                nameScript: e.nameScript,
                singers: e.singers,
                viewCount: e.viewCount,
              )))
          .toList(),
    );
  }
}
