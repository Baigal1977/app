import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/blurhash_image.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/singer.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/singer/singer.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:just_debounce_it/just_debounce_it.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool fetching = false;
  late SingerListResponse items;
  var controller = ScrollController();

  String searchValue = '';

  _Model() {
    controller.addListener(_listScrollEvent);
    loadSingers();
  }

  void setSearchValue(String e) {
    searchValue = e;
    notifyListeners();

    Debounce.milliseconds(1000, loadSingers, []);
  }

  void loadSingers() {
    final api = service<ApiService>();
    api.singers(query: searchValue).then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }

  void _listScrollEvent() {
    if (controller.position.maxScrollExtent > controller.offset + 200) return;
    if (items.meta.currentPage >= items.meta.lastPage) return;
    if (fetching) return;

    fetching = true;
    notifyListeners();

    final api = service<ApiService>();
    final currentPage = items.meta.currentPage;
    api.singers(page: currentPage + 1, query: searchValue).then((value) {
      info(value.data.length);
      final itemsToAdd = value.data;
      if (itemsToAdd.isNotEmpty) {
        items.data.addAll(value.data);
        items.meta = value.meta;
        items.links = value.links;
      }
      info(items.data.length);

      fetching = false;
      notifyListeners();
    });
  }
}

class HomeTabSingersView extends StatelessWidget {
  const HomeTabSingersView({Key? key}) : super(key: key);

  _Model _v(BuildContext context) => context.read<_Model>();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => AnimatedSwitcher(
        key: const ValueKey("list_singers_animated_switcher"),
        duration: 300.milliseconds,
        child: _renderBody(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top / 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _renderSearch(context),
          w12(),
          Expanded(child: _renderGrid(context)),
        ],
      ),
    );
  }

  Widget _renderGrid(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data.length);
    final data = context.select((_Model v) => v.items.data);
    if (total == 0) return const EmptyState('Мэдээлэл олдсонгүй');

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth / 2;
        return Scrollbar(
          controller: _v(context).controller,
          child: LayoutBuilder(
            builder: (context, constraints) => GridView.builder(
              padding: EdgeInsets.zero,
              controller: _v(context).controller,
              scrollDirection: Axis.vertical,
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: w,
                //maxCrossAxisExtent: (constraints.maxWidth - 120),
                //mainAxisExtent: (constraints.maxWidth - 120) / 2,
              ),
              itemCount: total,
              itemBuilder: (context, index) => _renderItem(context, data[index], index),
            ),
          ),
        );
      },
    );
  }

  Widget _renderSearch(BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);

    return RotatedBox(
      quarterTurns: 1,
      child: TextField(
        autofocus: false,
        onChanged: (e) => _v(context).setSearchValue(e),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
          prefixIcon: Icon(
            Icons.search,
            color: isLight ? Colors.black : Colors.white,
            size: 24,
          ),
          hintText: 'ᠬᠠᠮᠲᠤᠯᠢᠭ᠂ ᠳᠠᠭᠤᠴᠢᠨ ᠢᠶᠠᠷ ᠬᠠᠶᠢᠬᠤ',
          hintStyle: const TextStyle(fontFamily: 'Baiti', color: Color(0xff7d89f2), fontSize: 40),
          focusedBorder: const OutlineInputBorder(
            //borderSide: BorderSide(color: Colors.grey, width: 0.5),
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.zero,
          ),
          enabledBorder: const OutlineInputBorder(
            //borderSide: BorderSide(color: Colors.grey, width: 0.5),
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.zero,
          ),
        ),
        style: TextStyle(fontFamily: 'Baiti', fontSize: 23, color: isLight ? Colors.black : Colors.white),
      ),
    );
  }

  Widget _renderItem(BuildContext context, SingerListResponseData data, int index) {
    return InkWell(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
        push(context, SingerPage(data.id));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: pagePaddingVal),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 97 / 133,
              child: BlurHashImageView(
                hash: data.bigImgBlurHash,
                url: data.bigImgUrl,
                boxFit: BoxFit.contain,
                borderRadius: pagePaddingVal,
              ),
            ),
            w6(),
            MongolText(
              data.nameScript,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontFamily: 'MongolianScript',
                    fontSize: 16,
                  ),
              overflow: TextOverflow.fade,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
