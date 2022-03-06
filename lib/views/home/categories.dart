import 'package:flutter/material.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/category.dart';
import 'package:karaoke/views/empty/empty_state.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late CategoryListEntity items;
  var controller = ScrollController();

  _Model() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    api.categories().then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class HomeTabCategoriesView extends StatelessWidget {
  const HomeTabCategoriesView({Key? key}) : super(key: key);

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

    final items = context.select((_Model v) => v.items);
    return Scrollbar(
      controller: _v(context).controller,
      child: ListView.separated(
        controller: _v(context).controller,
        padding: pagePadding(context),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: MongolText(
              items.data[index].nameScript,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
            ),
            alignment: Alignment.center,
          );
        },
        separatorBuilder: (context, index) {
          return Container(
            width: 1,
            color: Theme.of(context).primaryColor.withOpacity(0.1),
          );
        },
        itemCount: total,
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();
}
