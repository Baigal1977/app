import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/cards/song.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:just_debounce_it/just_debounce_it.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool fetching = false;
  late SongListResponse items;
  final controller = ScrollController();

  String searchValue = '';

  _Model() {
    loadSongs();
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
    api.songs(page: currentPage + 1, query: searchValue).then((value) {
      info(value.toJson());
      items.data.addAll(value.data);
      items.meta = value.meta;
      items.links = value.links;

      fetching = false;
      notifyListeners();
    });
  }

  void setSearchValue(String e) {
    searchValue = e;
    notifyListeners();

    Debounce.milliseconds(1000, loadSongs, []);
  }

  void loadSongs() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    api.songs(query: searchValue).then((value) {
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
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top / 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _renderSearch(context),
          Expanded(child: _renderGrid(context)),
        ],
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderGrid(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data.length);
    if (total <= 0) return const EmptyState('Мэдээлэл олдсонгүй');

    final items = context.select((_Model v) => v.items);
    final data = items.data;
    if (data.isEmpty) return const EmptyState('Мэдээлэл олдсонгүй');

    return Scrollbar(
      controller: _v(context).controller,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GridView.builder(
            controller: _v(context).controller,
            scrollDirection: Axis.horizontal,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: constraints.maxHeight / 2,
              mainAxisExtent: constraints.maxWidth / 4,
              childAspectRatio: 1,
            ),
            itemCount: total,
            itemBuilder: (context, index) => SongListItemView(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                push(context, SongPage(data[index].id));
              },
              id: data[index].id,
              imageUrl: data[index].singers.first.smallImageUrl,
              name: data[index].nameScript,
            ),
          );
        },
      ),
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
          hintText: 'ᠳᠠᠭᠤᠨ ᠤ ᠨᠡᠷ᠎ᠡ ᠪᠡᠷ ᠬᠠᠶᠢᠬᠤ',
          // hintStyle: const TextStyle(fontFamily: 'MongolianScript', color: Color(0xff5c6bef), fontSize: 23),
          hintStyle: const TextStyle(fontFamily: 'Baiti', color: Color(0xff7d89f2), fontSize: 38),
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
        style: TextStyle(fontFamily: 'MongolianScript', color: isLight ? Colors.black : Colors.white),
      ),
    );
  }
}
