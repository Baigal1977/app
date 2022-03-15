import 'package:flutter/material.dart';
import 'package:karaoke/helpers/navigation.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/pages/type.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/type.dart';
import 'package:karaoke/views/empty/empty_state.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late TypeListResponse items;
  var controller = ScrollController();

  _Model() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    api.types().then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class HomeTabTypesView extends StatelessWidget {
  const HomeTabTypesView({Key? key}) : super(key: key);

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
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: pagePaddingVal * 2,
      runSpacing: pagePaddingVal * 3,
      children: items.data
          .asMap()
          .entries
          .map(
            (e) => _renderItem(context, e.key, e.value),
          )
          .toList(),
    );
  }

  Widget _renderItem(BuildContext context, int index, TypeListResponseData data) {
    return GestureDetector(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${index + 1}',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w200),
            ),
            h12(),
            MongolText(
              data.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
            ),
          ],
        ),
      ),
      onTap: () => push(context, TypePage(data)),
    );
  }
}
