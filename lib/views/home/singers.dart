import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/new/search.dart';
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
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:gerkaraoke/helpers/debounce.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:gerkaraoke/helpers/ext.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool fetching = false;
  bool showBackToTop = false;

  late SingerListResponse items;
  var controllerHorizontal = ScrollController();
  var controllerVertical = ScrollController();
  final searchController = TextEditingController();

  String searchValue = '';

  StreamSubscription? _directionSub;

  _Model(AppModel appModel) {
    controllerHorizontal.addListener(() => _listScrollEvent(controllerHorizontal));
    controllerVertical.addListener(() => _listScrollEvent(controllerVertical));
    loadSingers();

    searchController.addListener(() {
      setSearchValue(searchController.text);
    });

    appModel.tabIndexSubject.listen((event) {
      if (event == AppModel.tabSingers && searchController.text != '') {
        searchController.text = '';
      }
    });

    // Script mode changed → the list must be refetched so the API's
    // script=traditional filter applies (or is lifted).
    _directionSub = appModel.directionSubject.listen((_) {
      loading = true;
      notifyListeners();
      loadSingers();
    });
  }

  @override
  void dispose() {
    _directionSub?.cancel();
    super.dispose();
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

  void _listScrollEvent(ScrollController controller) {
    if (controller.offset > 100) {
      if (!showBackToTop) {
        showBackToTop = true;
        notifyListeners();
      }
    } else {
      if (showBackToTop) {
        showBackToTop = false;
        notifyListeners();
      }
    }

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
      create: (context) => _Model(context.read<AppModel>()),
      builder: (context, _) => AnimatedSwitcher(
        key: const ValueKey("list_singers_animated_switcher"),
        duration: 300.milliseconds,
        child: _renderMain(context),
      ),
    );
  }

  Widget _renderMain(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (!horizontal) {
      return _renderBody(context);
    }

    final showToTop = context.select((_Model v) => v.showBackToTop);
    final currentSongId = context.select((AppModel v) => v.currentSongId);

    return Stack(
      children: [
        Positioned.fill(child: _renderBody(context)),
        Positioned(
          right: 26,
          bottom: 26 + (currentSongId > 0 ? 80 : 0),
          child: AnimatedOpacity(
            opacity: showToTop ? 1.0 : 0.0,
            duration: 100.milliseconds,
            child: GestureDetector(
              onTap: () {
                final c1 = context.read<_Model>().controllerVertical;
                final c2 = context.read<_Model>().controllerHorizontal;

                if (c1.hasClients) c1.animateTo(0.0, duration: 100.milliseconds, curve: Curves.linear);
                if (c2.hasClients) c2.animateTo(0.0, duration: 100.milliseconds, curve: Curves.linear);
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  color: const Color(0xff9540ef),
                  child: const HeroIcon(
                    HeroIcons.magnifyingGlass,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderBody(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return _renderBodyHorizontal(context);
    }

    return _renderBodyVertical(context);
  }

  Widget _renderGrid(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data.length);
    final data = context.select((_Model v) => v.items.data);
    if (total == 0) return const EmptyState('Мэдээлэл олдсонгүй');

    return LayoutBuilder(builder: (context, constraints) {
      return Wrap(
        runSpacing: 36,
        spacing: 24,
        children: data
            .map((e) => SizedBox(
                  width: constraints.maxWidth / 2 - 12,
                  child: _renderItemNew(context, e),
                ))
            .toList(),
      );
    });
  }

  Widget _renderItemNew(BuildContext context, SingerListResponseData item) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (!horizontal) {
      return GestureDetector(
        onTap: () => push(context, SingerPage(item.id)),
        behavior: HitTestBehavior.translucent,
        child: AspectRatio(
          aspectRatio: 112 / 170,
          child: Stack(
            children: [
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl: item.bigImgUrl,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.25),
                        Colors.transparent,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 12,
                top: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    MongolText(
                      item.nameScript,
                      style: const TextStyle(
                        color: Color(0xfff2f4f7),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        //fontFamily: 'ClassicalMongolianDashitseden',
                        fontFamily: 'MongolianScript',
                      ),
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      textAlign: MongolTextAlign.bottom,
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 10,
                bottom: 12,
                child: Row(
                  children: [
                    const HeroIcon(
                      HeroIcons.musicalNote,
                      size: 12,
                      color: Color(0xffa63de5),
                    ),
                    w6(),
                    Text(
                      item.songsCount.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.mulish(
                        color: const Color(0xfff2f4f7),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => push(context, SingerPage(item.id)),
      behavior: HitTestBehavior.translucent,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: CachedNetworkImage(
              imageUrl: item.bigImgUrl,
              fit: BoxFit.cover,
            ),
          ),
          h12(),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: GoogleFonts.mulish(
                    color: const Color(0xfff2f4f7),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const HeroIcon(
                HeroIcons.musicalNote,
                size: 12,
                color: Color(0xffa63de5),
              ),
              w6(),
              Text(
                item.songsCount.toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.mulish(
                  color: const Color(0xfff2f4f7),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _renderBodyHorizontal(BuildContext context) {
    return Scrollbar(
      thumbVisibility: true,
      thickness: 3,
      controller: context.read<_Model>().controllerHorizontal,
      child: SingleChildScrollView(
        controller: context.read<_Model>().controllerHorizontal,
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20 + MediaQuery.of(context).padding.top,
          bottom: 20 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            renderSlogan(),
            h6(),
            renderTitle('Хамтлаг, дуучид'),
            h24(),
            renderSearch(
              context,
              //onChanged: (e) => _v(context).setSearchValue(e),
              controller: _v(context).searchController,
              hint: 'Хамтлаг, дуучнаар хайх',
            ),
            h36(),
            _renderGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _renderBodyVertical(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight > 600 ? 600 : constraints.maxHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 28 + MediaQuery.of(context).padding.top,
                    bottom: 28 + MediaQuery.of(context).padding.bottom,
                  ),
                  child: NewSearchVertical(
                    hint: 'ᠬᠠᠮᠲᠤᠯᠢᠭ᠂ ᠳᠠᠭᠤᠴᠢᠨ ᠢ᠋ᠶᠠᠷ ᠬᠠᠶᠢᠬᠤ',
                    onChange: (e) => _v(context).setSearchValue(e),
                  ),
                ),
              );
            },
          ),
          w26(),
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              thickness: 3,
              controller: context.read<_Model>().controllerVertical,
              child: SingleChildScrollView(
                controller: context.read<_Model>().controllerVertical,
                padding: EdgeInsets.only(
                  top: 28 + MediaQuery.of(context).padding.top,
                  bottom: 28 + MediaQuery.of(context).padding.bottom,
                  right: 28,
                ),
                child: _renderGrid(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
