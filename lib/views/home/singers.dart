import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/singer.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late SingerListEntity items;
  var controller = ScrollController();

  _Model() {
    final api = service<ApiService>();
    api.singers().then((value) {
      items = value;
      loading = false;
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
    final items = context.select((_Model v) => v.items);
    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            controller: _v(context).controller,
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              maxCrossAxisExtent: constraints.maxHeight / 3,
              mainAxisExtent: constraints.maxWidth / 2,
              childAspectRatio: 1,
            ),
            itemCount: 100,
            itemBuilder: (context, index) => Container(
              color: index % 2 == 0 ? Colors.blue : Colors.yellow,
              child: Column(
                children: [
                  Text('${index + 1}'),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              MongolText(
                                items.data[index].nameScript,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Image.network(
                            'https://64.media.tumblr.com/ea54e7919700c2063e96d0097faa6d02/tumblr_pmebde43yX1rwnoyho4_1280.jpg',
                            fit: BoxFit.cover,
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

    return Scrollbar(
      controller: _v(context).controller,
      child: ListView.separated(
        controller: _v(context).controller,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return Container(
            color: index % 2 == 0 ? Colors.blue : Colors.yellow,
            width: MediaQuery.of(context).size.width,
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
