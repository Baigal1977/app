import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/cards/song.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/user/saved.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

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
    final savedItems = context.select((AppModel v) => v.savedItems);
    if (savedItems == null) return const Loading(key: ValueKey(0));
    if (savedItems.data.isEmpty) return const EmptyState('Мэдээлэл олдсонгүй');

    return Column(
      children: [
        SingleChildScrollView(
          child: Column(),
        ),
      ],
    );
    return _renderGrid(context, savedItems.data, savedItems.data.length);
  }

  Widget _renderGrid(
      BuildContext context, List<SavedSongListResponseData> data, int total) {
    return Scrollbar(
      controller: context.read<_Model>().controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            controller: context.read<_Model>().controller,
            padding:
                EdgeInsets.only(top: MediaQuery.of(context).padding.top / 3),
            //padding: MediaQuery.of(context).padding,
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: constraints.maxHeight / 2,
              mainAxisExtent: constraints.maxWidth / 5,
              childAspectRatio: 1,
            ),
            itemCount: total,
            itemBuilder: (context, index) => SongListItemView(
              id: data[index].id,
              imageUrl: data[index].singers.first.smallImageUrl,
              name: data[index].nameScript,
            ),
          );
        },
      ),
    );
  }
}
