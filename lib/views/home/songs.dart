import 'package:flutter/material.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/song.dart';
import 'package:karaoke/views/empty/empty_state.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late SongListEntity items;
  final controller = ScrollController();

  _Model() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    api.songs().then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class HomeTabSongsView extends StatelessWidget {
  const HomeTabSongsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => AnimatedSwitcher(
        duration: 300.milliseconds,
        child: _renderBody(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data?.length ?? 0);
    if (total <= 0) return const EmptyState('Мэдээлэл олдсонгүй');

    final items = context.select((_Model v) => v.items);
    final data = items.data;
    if (data == null) return const EmptyState('Мэдээлэл олдсонгүй');

    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            padding: pagePadding(context),
            controller: _v(context).controller,
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              maxCrossAxisExtent: constraints.maxHeight / 3,
              mainAxisExtent: constraints.maxWidth / 3,
              childAspectRatio: 1,
            ),
            itemCount: total,
            itemBuilder: (context, index) => Container(
              //color: index % 2 == 0 ? Colors.blue : Colors.yellow,
              margin: const EdgeInsets.all(pagePaddingVal / 2),
              child: Column(
                children: [
                  Text(
                    '${index + 1}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w200,
                        ),
                  ),
                  h12(),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MongolText(
                                data[index].nameScript,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
                              ),
                            ],
                          ),
                        ),
                        w12(),
                        Expanded(
                          flex: 2,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: data[index]
                                      .singers
                                      ?.map(
                                        (e) => Expanded(
                                          child: Image.network(
                                            e.smallImageUrl!,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      )
                                      .toList() ??
                                  [],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();
}
