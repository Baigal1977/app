import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/components/blurhash_image.dart';
import 'package:gerkaraoke/components/card_image_new.dart';
import 'package:gerkaraoke/components/cards/image.dart';
import 'package:gerkaraoke/components/nav_button.dart';
import 'package:gerkaraoke/components/slider.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/contact.dart';
import 'package:gerkaraoke/pages/products/products.dart';
import 'package:gerkaraoke/pages/singer.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/pages/song_list.dart';
import 'package:gerkaraoke/pages/types.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:gerkaraoke/views/divider.dart';
import 'package:gerkaraoke/views/home/types.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

import '../../components/view_page.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late HomeResponse response;

  StreamSubscription? _directionSub;

  _Model(AppModel appModel) {
    _load();
    // Script mode changed → refetch home so sections/sliders reflect the
    // script=traditional filter.
    _directionSub = appModel.directionSubject.listen((_) {
      loading = true;
      notifyListeners();
      _load();
    });
  }

  void _load() {
    final api = service<ApiService>();
    api.home().then((value) {
      response = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _directionSub?.cancel();
    super.dispose();
  }
}

class HomeTabSectionView extends StatelessWidget {
  const HomeTabSectionView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => _Model(context.read<AppModel>()),
      builder: (context, _) => _renderBody(context),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20).copyWith(
        top: 20 + MediaQuery.of(context).padding.top,
      ),
      child: Column(
        children: [
          _renderSlider(context),
          h26(),
          _renderMenuNew(context),
          h26(),
          _renderSection1(context),
          h26(),
          _renderSection2(context),
          ..._extraSections(context),
        ],
      ),
    );
  }

  /// Suggested (admin-curated) + "newly added" month buckets. Each is rendered
  /// only when the backend returned songs for it.
  List<Widget> _extraSections(BuildContext context) {
    final songs = context.select((_Model v) => v.response.songs);
    final out = <Widget>[];
    if (songs.suggested.isNotEmpty) {
      out.add(h26());
      out.add(_renderSongSection(
          context, 'Санал болгох', 'ᠰᠠᠨᠠᠯ ᠪᠣᠯᠭᠠᠬᠤ', songs.suggested));
    }
    for (final g in songs.monthly) {
      if (g.songs.isEmpty) continue;
      out.add(h26());
      out.add(_renderSongSection(
          context, g.label, _bichigMonthLabel(g), g.songs));
    }
    return out;
  }

  /// Traditional-script month title built from `month` ("YYYY-MM"), since the
  /// API's `label` is Cyrillic only ("2026 оны 7-р сар"). Uses Mongolian
  /// digits (U+1810–U+1819): "᠒᠐᠒᠖ ᠣᠨ ᠤ ᠗ ᠳᠤᠭᠠᠷ ᠰᠠᠷ ᠠ".
  String _bichigMonthLabel(HomeMonthGroup g) {
    final parts = g.month.split('-');
    if (parts.length < 2) return g.label;
    final year = _mongolDigits(parts[0]);
    final month = _mongolDigits('${int.tryParse(parts[1]) ?? parts[1]}');
    return '$year ᠣᠨ ᠤ $month ᠳᠤᠭᠠᠷ ᠰᠠᠷ ᠠ';
  }

  String _mongolDigits(String input) => input.replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => String.fromCharCode(0x1810 + (m[0]!.codeUnitAt(0) - 0x30)));

  /// Generic titled horizontal song strip (mirrors _renderSection1), reused for
  /// the suggested + monthly sections. Handles Cyrillic + Bichig layouts.
  Widget _renderSongSection(
    BuildContext context,
    String cyrTitle,
    String bichigTitle,
    List<HomeSong> items,
  ) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (horizontal) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cyrTitle,
                style: GoogleFonts.mulish(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: () =>
                    push(context, SongListPage(cyrTitle, bichigTitle, items)),
                child: Text(
                  'Бүгдийг үзэх',
                  style: GoogleFonts.mulish(
                    color: const Color(0xfff2f4f7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  items.map((e) => _renderSectionSongNew(context, e)).toList(),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => push(context, SongListPage(cyrTitle, bichigTitle, items)),
          child: MongolText(
            bichigTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontFamily: 'ClassicalMongolianDashitseden',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        w20(),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  items.map((e) => _renderSectionSongNew(context, e)).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderSection1(BuildContext context) {
    final items = context.select((_Model v) => v.response.songs.latest);
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (horizontal) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Шинээр нэмэгдсэн',
                style: GoogleFonts.mulish(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: () => push(context, SongListPage('Шинээр нэмэгдсэн', 'ᠰᠢᠨ ᠡ ᠪᠡᠷ ᠨᠡᠮᠡᢉᠳᠡᢉᠰᠡᠨ', items)),
                child: Text(
                  'Бүгдийг үзэх',
                  style: GoogleFonts.mulish(
                    color: const Color(0xfff2f4f7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items.map((e) => _renderSectionSongNew(context, e)).toList(),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => push(context, SongListPage('Шинээр нэмэгдсэн', 'ᠰᠢᠨ ᠡ ᠪᠡᠷ ᠨᠡᠮᠡᢉᠳᠡᢉᠰᠡᠨ', items)),
          child: const MongolText(
            'ᠰᠢᠨ ᠡ ᠪᠡᠷ ᠨᠡᠮᠡᢉᠳᠡᢉᠰᠡᠨ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontFamily: 'ClassicalMongolianDashitseden',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        w20(),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items.map((e) => _renderSectionSongNew(context, e)).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderSection2(BuildContext context) {
    final items = context.select((_Model v) => v.response.songs.popular);
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (horizontal) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Их дуулагдсан',
                style: GoogleFonts.mulish(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: () => push(context, SongListPage('Их дуулагдсан', 'ᠶᠡᠬᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ', items)),
                child: Text(
                  'Бүгдийг үзэх',
                  style: GoogleFonts.mulish(
                    color: const Color(0xfff2f4f7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items.map((e) => _renderSectionSongNew(context, e)).toList(),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => push(context, SongListPage('Их дуулагдсан', 'ᠶᠡᠬᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ', items)),
          child: const MongolText(
            'ᠶᠡᠬᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontFamily: 'ClassicalMongolianDashitseden',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        w20(),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items.map((e) => _renderSectionSongNew(context, e)).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderSection3(BuildContext context) {
    final items = context.select((_Model v) => v.response.songs.popular);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _renderHeader('ᠬᠠᠮᠲᠤᠯᠢᠭ ᠳᠠᠭᠤᠴᠢᠳ', context),
          w24(),
          ...items
              .map((e) => GestureDetector(
                    onTap: () => push(context, SingerPage(e.singers.first.id)),
                    child: CardImageView(
                      width: MediaQuery.of(context).size.width / 3,
                      name: e.nameScript,
                      imageUrl: e.singers.first.smallImageUrl,
                      hash: e.singers.first.smallImageBlurHash,
                    ),
                  ))
              .toList(),
        ],
      ),
    );
  }

  Widget _renderHeader(String label, BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xff5c6bef),
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
              child: Container(
                width: 25.0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(isLight ? 0.15 : 0.5),
                ),
                child: Center(
                  child: Transform.translate(
                    offset: const Offset(-4, 0),
                    child: MongolText(
                      label,
                      style: TextStyle(
                        fontFamily: 'Baiti',
                        fontSize: 28,
                        color: isLight ? const Color(0xff272727) : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 2,
                height: 10,
                decoration: BoxDecoration(
                  color: const Color(0xff5c6bef),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                width: 2,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xff5c6bef),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: 2,
                height: 10,
                decoration: BoxDecoration(
                  color: const Color(0xff5c6bef),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _renderSlider(BuildContext context) {
    final response = context.select((_Model v) => v.response);
    return ImageSliderView(images: response.sliders);
  }

  Widget _renderMenuNew(BuildContext context) {
    final app = context.read<AppModel>();
    final response = context.select((_Model v) => v.response);
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    return Row(
      children: [
        Expanded(
          child: AspectRatio(
            aspectRatio: 103 / 139,
            child: _renderMenuItemNew(
              context,
              horizontal ? 'Бүх дуу' : 'ᠪᠦᢈᠦ ᠳᠠᠭᠤᠤ',
              response.menus.songs.hash,
              'assets/img/1.png',
              'assets/icons/music-album.svg',
              30,
              () => app.changeTab(AppModel.tabSongs),
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: AspectRatio(
            aspectRatio: 103 / 139,
            child: _renderMenuItemNew(
              context,
              horizontal ? 'Хамтлаг\nдуучид' : 'ᠬᠠᠮᠲᠤᠯᠢᠭ\nᠳᠠᠭᠤᠴᠢᠨ',
              response.menus.singers.hash,
              'assets/img/2.png',
              'assets/icons/iconamoon_music-album-bold.svg',
              40,
              () => app.changeTab(AppModel.tabSingers),
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: AspectRatio(
            aspectRatio: 103 / 139,
            child: _renderMenuItemNew(
              context,
              horizontal ? 'Aнгилал' : 'ᠠᠩᠭᠢᠯᠠᠯ',
              response.menus.types.hash,
              'assets/img/3.png',
              'assets/icons/menu.svg',
              40,
              () => push(context, const TypesPage()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderMenuItemNew(
    BuildContext context,
    String label,
    String hash,
    String image,
    String icon,
    double height,
    Function()? onPressed,
  ) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.translucent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Stack(
          children: [
            Positioned.fill(
              child: Transform.scale(
                scale: 1.5,
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 8,
              child: SvgPicture.asset(
                icon,
                height: height,
                color: Colors.white,
              ),
            ),
            Positioned(
              left: horizontal ? 17 : 10,
              bottom: horizontal ? 24 : 12,
              child: horizontal
                  ? Text(
                      label,
                      style: GoogleFonts.mulish(
                        color: const Color(0xfff2f4f7),
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  : MongolText(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: 'ClassicalMongolianDashitseden',
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _renderSectionSongNew(BuildContext context, HomeSong e) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (!horizontal) {
      return GestureDetector(
        onTap: () => push(context, SongPage(e.id)),
        behavior: HitTestBehavior.translucent,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 9),
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                border: Border.all(
                  color: const Color(0x26ffffff),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  e.singers.first.smallImageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            h6(),
            Row(
              children: [
                const HeroIcon(
                  HeroIcons.microphone,
                  style: HeroIconStyle.solid,
                  size: 16,
                  color: Color(0xffa63de5),
                ),
                const SizedBox(width: 6),
                Text(
                  e.playCount.toString(),
                  style: GoogleFonts.mulish(
                    color: const Color(0xfff2f4f7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            h12(),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: 240,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MongolText(
                    e.nameScript,
                    style: const TextStyle(
                      color: Color(0xfff2f4f7),
                      fontSize: 20,
                      fontFamily: 'ClassicalMongolianDashitseden',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  MongolText(
                    e.singers.map((singer) => singer.nameScript).join(", "),
                    style: const TextStyle(
                      color: Color(0xccf2f4f7),
                      fontFamily: 'ClassicalMongolianDashitseden',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => push(context, SongPage(e.id)),
      child: Padding(
        padding: const EdgeInsets.only(right: 18),
        child: SizedBox(
          width: 130,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  width: 130,
                  height: 130,
                  color: Colors.white.withOpacity(0.1),
                  child: Image.network(
                    e.singers.first.smallImageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      e.singers.map((singer) => singer.name).join(', '),
                      overflow: TextOverflow.clip,
                      maxLines: 1,
                      style: GoogleFonts.mulish(
                        color: const Color(0xfff2f4f7),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const HeroIcon(
                    HeroIcons.microphone,
                    style: HeroIconStyle.solid,
                    size: 16,
                    color: Color(0xffa63de5),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    e.playCount.toString(),
                    style: GoogleFonts.mulish(
                      color: const Color(0xfff2f4f7),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                e.name,
                style: GoogleFonts.mulish(
                  color: const Color(0xff808080),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
