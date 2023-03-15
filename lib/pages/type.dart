import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/cards/song.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:gerkaraoke/services/entities/type.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: navActions(context),
      ),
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
        style: TextStyle(fontFamily: 'MongolianScript', color: isLight ? Colors.black : Colors.white),
      ),
    );
  }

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
