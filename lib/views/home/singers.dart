import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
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

    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            controller: _v(context).controller,
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: constraints.maxHeight / 3,
              mainAxisExtent: constraints.maxWidth / 2,
              childAspectRatio: 1,
            ),
            itemCount: total,
            itemBuilder: (context, index) => Container(
              padding: const EdgeInsets.all(pagePaddingVal / 2),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 0.1),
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
                        Expanded(
                          flex: 1,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MongolText(
                                data[index].nameScript,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontFamily: 'MongolianScript'),
                              ),
                            ],
                          ),
                        ),
                        w6(),
                        Expanded(
                          flex: 2,
                          child: ClipRRect(
                            child: Image.network(
                              data[index].smallImageUrl ?? '',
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
                            ),
                            borderRadius: BorderRadius.circular(pagePaddingVal / 4),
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
