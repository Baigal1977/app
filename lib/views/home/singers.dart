import 'package:flutter/material.dart';
import 'package:karaoke/helpers/navigation.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/pages/singer.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/singer/singer.dart';
import 'package:karaoke/views/empty/empty_state.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool fetching = false;
  late SingerListResponse items;
  var controller = ScrollController();

  _Model() {
    final api = service<ApiService>();
    api.singers().then((value) {
      items = value;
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
    api.singers(page: currentPage + 1).then((value) {
      final itemsToAdd = value.data;
      if (itemsToAdd.isNotEmpty) {
        items.data.addAll(value.data);
        items.meta = value.meta;
        items.links = value.links;
      }

      fetching = false;
      notifyListeners();
    });
  }
}

class HomeTabSingersView extends StatelessWidget {
  const HomeTabSingersView({Key? key}) : super(key: key);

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

    final total = context.select((_Model v) => v.items.data.length);
    if (total <= 0) return const EmptyState('Мэдээлэл олдсонгүй');

    final data = context.select((_Model v) => v.items.data);
    if (data.isEmpty) return const EmptyState('Мэдээлэл олдсонгүй');

    return _renderGrid(context, total, data);
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderGrid(BuildContext context, int total, List<SingerListResponseData> data) {
    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          controller: _v(context).controller,
          scrollDirection: Axis.horizontal,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: constraints.maxHeight / 3,
            mainAxisExtent: constraints.maxWidth / 2,
            childAspectRatio: 1,
          ),
          itemCount: total,
          itemBuilder: (context, index) => _renderItem(context, data[index], index),
        ),
      ),
    );
  }

  Widget _renderItem(BuildContext context, SingerListResponseData data, int index) {
    return GestureDetector(
      onTap: () => push(context, SingerPage(data)),
      child: Container(
        padding: const EdgeInsets.all(pagePaddingVal / 2),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                  image: DecorationImage(
                    image: NetworkImage(data.smallImgUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            w6(),
            MongolText(
              data.nameScript,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
              overflow: TextOverflow.fade,
            ),
          ],
        ),
      ),
    );
  }
}
