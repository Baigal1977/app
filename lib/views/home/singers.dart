import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/singer.dart';
import 'package:karaoke/views/empty/empty_state.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool fetching = false;
  late SingerListEntity items;
  var controller = ScrollController();
  double titleOffsetX = 0;

  _Model() {
    final api = service<ApiService>();
    api.singers().then((value) {
      items = value;
      loading = false;
      notifyListeners();
    });

    controller.addListener(_listScrollEvent);
    controller.addListener(_listScrollEventForTitle);
  }

  void _listScrollEvent() {
    if (controller.position.maxScrollExtent > controller.offset + 400) return;
    if (fetching) return;
    if ((items.meta?.currentPage ?? 1) == (items.meta?.lastPage ?? -1)) return;

    fetching = true;
    notifyListeners();

    final api = service<ApiService>();
    final currentPage = items.meta?.currentPage ?? 1;
    api.singers(page: currentPage + 1).then((value) {
      final itemsToAdd = value.data ?? [];
      if (itemsToAdd.isNotEmpty) {
        items.data?.addAll(value.data ?? []);
        items.meta = value.meta;
        items.links = value.links;
      }

      fetching = false;
      notifyListeners();
    });
  }

  void _listScrollEventForTitle() {
    titleOffsetX = controller.offset < 0 ? 0 : controller.offset;
    notifyListeners();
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

    final total = context.select((_Model v) => v.items.data?.length ?? 0);
    if (total <= 0) return const EmptyState('Мэдээлэл олдсонгүй');

    final data = context.select((_Model v) => v.items.data);
    if (data == null) return const EmptyState('Мэдээлэл олдсонгүй');

    final titleOffsetX = context.select((_Model v) => v.titleOffsetX);
    return Stack(
      children: [
        Positioned.fill(child: _renderGrid(context, total, data)),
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

  Widget _renderItem(
    BuildContext context,
    SingerListEntityData data,
    int index,
  ) {
    return Container(
      padding: const EdgeInsets.all(pagePaddingVal / 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300, width: 0.1),
      ),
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
                MongolText(
                  data.nameScript,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontFamily: 'MongolianScript'),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                ),
                w6(),
                Expanded(
                  child: ClipRRect(
                    child: Image.network(
                      data.smallImageUrl ?? '',
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, event) {
                        if (event == null) return child;
                        return Container(
                          color: Colors.grey.withOpacity(0.2),
                          child: SpinKitChasingDots(
                            color: Colors.grey.withOpacity(0.2),
                            size: 24,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderTitle(BuildContext context) {
    return SizedBox(
      width: pagePaddingVal * 4,
      child: Align(
        child: MongolText(
          'ᠬᠠᠮᠲᠤᠯᠢᠭ ᠳᠠᠭᠤᠴᠢᠳ',
          style: Theme.of(context)
              .textTheme
              .displaySmall
              ?.copyWith(fontFamily: 'MongolianScript', color: Colors.black),
        ),
        alignment: Alignment.center,
      ),
    );
  }

  Widget _renderGrid(
    BuildContext context,
    int total,
    List<SingerListEntityData> data,
  ) {
    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          padding: const EdgeInsets.only(left: pagePaddingVal * 4),
          controller: _v(context).controller,
          scrollDirection: Axis.horizontal,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: constraints.maxHeight / 3,
            mainAxisExtent: constraints.maxWidth / 2.4,
            childAspectRatio: 1,
          ),
          itemCount: total,
          itemBuilder: (context, index) => _renderItem(
            context,
            data[index],
            index,
          ),
        ),
      ),
    );
  }
}
