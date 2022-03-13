import 'package:flutter/material.dart';
import 'package:karaoke/helpers/log.dart';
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
  bool fetching = false;
  late SongListEntity items;
  final controller = ScrollController();
  double titleOffsetX = 0;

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

    controller.addListener(_listScrollEvent);
    controller.addListener(_listScrollEventForTitle);
  }

  void _listScrollEvent() {
    if (controller.position.maxScrollExtent > controller.offset + 400) return;
    if (fetching) return;

    fetching = true;
    notifyListeners();

    final api = service<ApiService>();
    final currentPage = items.meta?.currentPage ?? 1;
    api.songs(page: currentPage + 1).then((value) {
      info(value.toJson());
      items.data?.addAll(value.data ?? []);
      items.meta = value.meta;
      items.links = value.links;

      fetching = false;
      notifyListeners();
    });
  }

  void _listScrollEventForTitle() {
    titleOffsetX = controller.offset < 0 ? 0 : controller.offset;
    notifyListeners();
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

    final titleOffsetX = context.select((_Model v) => v.titleOffsetX);
    return Stack(
      children: [
        Positioned.fill(child: _renderGrid(context, data, total)),
        Positioned(
          left: -titleOffsetX,
          top: 0,
          bottom: 0,
          child: _renderTitle(context),
        ),
      ],
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderGrid(BuildContext context, List<SongEntity> data, int total) {
    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            padding: const EdgeInsets.only(left: pagePaddingVal * 4),
            controller: _v(context).controller,
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              // crossAxisSpacing: pagePaddingVal,
              // mainAxisSpacing: pagePaddingVal,
              maxCrossAxisExtent: constraints.maxHeight / 3,
              mainAxisExtent: constraints.maxWidth / 4,
              childAspectRatio: 1,
            ),
            itemCount: total,
            itemBuilder: (context, index) => _renderItem(
              context,
              data[index],
              index,
            ),
          );
        },
      ),
    );
  }

  Widget _renderTitle(BuildContext context) {
    return SizedBox(
      width: pagePaddingVal * 4,
      child: Align(
        child: MongolText(
          'ᠪᠦᠬᠦ ᠳᠠᠭᠤᠤ',
          style: Theme.of(context)
              .textTheme
              .displaySmall
              ?.copyWith(fontFamily: 'MongolianScript', color: Colors.black),
        ),
        alignment: Alignment.center,
      ),
    );
  }

  Widget _renderItem(BuildContext context, SongEntity data, int index) {
    return Container(
      padding: const EdgeInsets.all(pagePaddingVal / 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 0.1),
      ),
      child: Column(
        children: [
          _renderOrderNumber(context, index + 1),
          h6(),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MongolText(
                  data.nameScript ?? '-',
                  overflow: TextOverflow.fade,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontFamily: 'MongolianScript'),
                  maxLines: 1,
                ),
                w6(),
                Expanded(
                  flex: 2,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: data.singers
                              ?.map(
                                (e) => Expanded(
                                  child: Image.network(
                                    e.smallImageUrl ?? '',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error,
                                            stackTrace) =>
                                        Container(color: Colors.grey.shade100),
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
    );
  }

  Widget _renderOrderNumber(BuildContext context, int n) {
    return Text(
      '$n',
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w200,
            overflow: TextOverflow.fade,
          ),
    );
  }
}
