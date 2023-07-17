import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/cards/song.dart';
import 'package:gerkaraoke/components/new/search.dart';
import 'package:gerkaraoke/components/new/song_item.dart';
import 'package:gerkaraoke/components/new/song_item_vertical.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/services/entities/type.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:heroicons/heroicons.dart';
import 'package:just_debounce_it/just_debounce_it.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  final int id;

  bool loading = true;
  bool fetching = false;

  late SongListResponse items;

  final controller = ScrollController();

  String searchValue = '';

  _Model(this.id) {
    final api = service<ApiService>();
    api.typeDetail(id).then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });

    loadSongs();
    controller.addListener(_listScrollEvent);
  }

  void setSearchValue(String e) {
    searchValue = e;
    notifyListeners();

    Debounce.milliseconds(1000, loadSongs, []);
  }

  void _listScrollEvent() {
    if (controller.position.maxScrollExtent > controller.offset + 400) return;
    if (items.meta.currentPage >= items.meta.lastPage) return;
    if (fetching) return;

    fetching = true;
    notifyListeners();

    final api = service<ApiService>();
    final currentPage = items.meta.currentPage;
    api.typeDetail(id, query: searchValue, page: currentPage + 1).then((value) {
      info(value.toJson());
      items.data.addAll(value.data);
      items.meta = value.meta;
      items.links = value.links;

      fetching = false;
      notifyListeners();
    });
  }

  void loadSongs() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    api.typeDetail(id, query: searchValue).then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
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
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            left: 26,
          ),
          child: Row(
            children: [
              renderLeading(context),
            ],
          ),
        ),
      ),
      body: ChangeNotifierProvider(
        create: (_) => _Model(data.id),
        builder: (context, _) => BackgroundImage(
          child: _renderBody(context),
        ),
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderBody(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top,
          left: 26,
          right: 26,
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // renderLeading(context),
            h36(),
            renderSlogan(),
            h6(),
            renderTitle(data.nameNew),
            h20(),
            renderSearch(context, (e) => _v(context).setSearchValue(e)),
            h36(),
            _renderList(context),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: 28 + MediaQuery.of(context).padding.top,
              bottom: 28 + MediaQuery.of(context).padding.bottom,
            ),
            child: NewSearchVertical(
              hint: 'ᠳᠠᠭᠤᠨ ᠤ᠋ ᠨᠡᠷ᠎ᠡ ᠪᠡᠷ ᠬᠠᠶᠢᠬᠤ',
              onChange: (e) => _v(context).setSearchValue(e),
            ),
          ),
          w26(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: 28 + MediaQuery.of(context).padding.top,
                bottom: 28 + MediaQuery.of(context).padding.bottom,
              ),
              child: _renderList(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderList(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data.length);
    if (total <= 0) return const EmptyState('Мэдээлэл олдсонгүй');

    final items = context.select((_Model v) => v.items);
    final data = items.data;
    if (data.isEmpty) return const EmptyState('Мэдээлэл олдсонгүй');

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return Column(
        children: data.map((e) => NewSongItem(e)).toList(),
      );
    }

    return Wrap(
      runSpacing: 20,
      children: data.map((e) => NewSongItemVertical(e)).toList(),
    );
  }
}
