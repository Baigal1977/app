import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/cards/song.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/services/entities/type.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool fetching = false;

  late SongListResponse items;

  final controller = ScrollController();

  _Model(int id) {
    final api = service<ApiService>();
    api.typeDetail(id).then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });

    controller.addListener(_listScrollEvent);
  }

  void _listScrollEvent() {
    if (controller.position.maxScrollExtent > controller.offset + 400) return;
    if (items.meta.currentPage >= items.meta.lastPage) return;
    if (fetching) return;

    fetching = true;
    notifyListeners();

    final api = service<ApiService>();
    final currentPage = items.meta.currentPage;
    api.songs(page: currentPage + 1).then((value) {
      info(value.toJson());
      items.data.addAll(value.data);
      items.meta = value.meta;
      items.links = value.links;

      fetching = false;
      notifyListeners();
    });
  }
}

class TypePage extends StatelessWidget {
  const TypePage(
    this.data, {
    Key? key,
  }) : super(key: key);

  final TypeListResponseData data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ChangeNotifierProvider(
        create: (_) => _Model(data.id),
        builder: (context, _) => BackgroundImage(
          child: SafeArea(
            child: _renderBody(context),
          ),
        ),
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data.length);
    if (total <= 0) return const EmptyState('Мэдээлэл олдсонгүй');

    final items = context.select((_Model v) => v.items);
    final data = items.data;
    if (data.isEmpty) return const EmptyState('Мэдээлэл олдсонгүй');

    return _renderGrid(context, data, total);
  }

  Widget _renderGrid(BuildContext context, List<SongListResponseData> data, int total) {
    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            controller: _v(context).controller,
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: constraints.maxHeight / 2,
              mainAxisExtent: constraints.maxWidth / 4.5,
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
