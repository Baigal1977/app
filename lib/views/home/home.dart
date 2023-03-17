import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/blurhash_image.dart';
import 'package:gerkaraoke/components/card_image_new.dart';
import 'package:gerkaraoke/components/cards/image.dart';
import 'package:gerkaraoke/components/slider.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/products/products.dart';
import 'package:gerkaraoke/pages/singer.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:gerkaraoke/views/divider.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late HomeResponse response;

  _Model() {
    final api = service<ApiService>();
    api.home().then((value) {
      response = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class HomeTabSectionView extends StatelessWidget {
  const HomeTabSectionView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => _renderBody(context),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    return Column(
      children: [
        h24(),
        _renderSlider(context),
        const DividerView(),
        _renderMenu(context),
        const DividerView(),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _renderSection1(context)),
                w12(),
                Expanded(child: _renderSection2(context)),
              ],
            ),
          ),
        ),

        // const DividerView(),
        // _renderSection3(context),
      ],
    );

    return Scrollbar(
      child: SingleChildScrollView(
        padding: MediaQuery.of(context).padding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            h24(),
            _renderSlider(context),
            const DividerView(),
            _renderMenu(context),
            const DividerView(),
            // _renderSection1(context),
            // const DividerView(),
            // _renderSection2(context),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _renderSection1(context)),
                  w12(),
                  Expanded(child: _renderSection2(context)),
                ],
              ),
            ),

            // const DividerView(),
            // _renderSection3(context),
            h24(),
          ],
        ),
      ),
    );
  }

  Widget _renderSection1(BuildContext context) {
    final items = context.select((_Model v) => v.response.songs.latest);
    final isLight = context.select((AppModel v) => v.isLight);

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //_renderHeader('ᠰᠢᠨ᠎ᠡ ᠳᠠᠭᠤᠤ', context),
        _renderHeader('ᠰᠢᠨ᠎ᠡ ᠪᠡᠷ ᠨᠡᠮᠡᠭᠳᠡᠭᠰᠡᠨ', context),
        w12(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: items
                  .map(
                    (e) => GestureDetector(
                      onTap: () => push(context, SongPage(e.id)),
                      child: CardImageViewNew(e),
                      // child: CardImageView(
                      //   width: MediaQuery.of(context).size.width / 3,
                      //   name: e.nameScript,
                      //   singerName: e.singers.first.nameScript,
                      //   imageUrl: e.singers.first.smallImageUrl,
                      //   hash: e.singers.first.smallImageBlurHash,
                      //   count: e.playCount,
                      // ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //_renderHeader('ᠰᠢᠨ᠎ᠡ ᠳᠠᠭᠤᠤ ᠎ᠨᠤᠭᠤᠳ', context),
          _renderHeader('ᠰᠢᠨ᠎ᠡ ᠳᠠᠭᠤᠤ', context),
          w24(),
          ...items
              .map((e) => GestureDetector(
                    onTap: () => push(context, SongPage(e.id)),
                    child: CardImageView(
                      width: MediaQuery.of(context).size.width / 3,
                      name: e.nameScript,
                      singerName: e.singers.first.nameScript,
                      imageUrl: e.singers.first.smallImageUrl,
                      hash: e.singers.first.smallImageBlurHash,
                      count: e.playCount,
                    ),
                  ))
              .toList(),
        ],
      ),
    );
  }

  Widget _renderSection2(BuildContext context) {
    final items = context.select((_Model v) => v.response.songs.popular);

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //_renderHeader('ᠶᠡᢈᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ', context),
        _renderHeader('ᠶᠡᠬᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ', context),
        w12(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: items
                  .map((e) => GestureDetector(
                        onTap: () => push(context, SongPage(e.id)),
                        child: CardImageViewNew(e),
                        // child: CardImageView(
                        //   width: MediaQuery.of(context).size.width / 3,
                        //   name: e.nameScript,
                        //   singerName: e.singers.first.nameScript,
                        //   imageUrl: e.singers.first.smallImageUrl,
                        //   hash: e.singers.first.smallImageBlurHash,
                        //   count: e.playCount,
                        // ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _renderHeader('ᠶᠡᢈᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ', context),
          w24(),
          ...items
              .map((e) => GestureDetector(
                    onTap: () => push(context, SongPage(e.id)),
                    child: CardImageView(
                      width: MediaQuery.of(context).size.width / 3,
                      name: e.nameScript,
                      singerName: e.singers.first.nameScript,
                      imageUrl: e.singers.first.smallImageUrl,
                      hash: e.singers.first.smallImageBlurHash,
                      count: e.playCount,
                    ),
                  ))
              .toList(),
        ],
      ),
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
    return MongolText(
      label,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
    );
  }

  Widget _renderSlider(BuildContext context) {
    final response = context.select((_Model v) => v.response);
    return ImageSliderView(images: response.sliders);
  }

  Widget _renderMenu(BuildContext context) {
    final response = context.select((_Model v) => v.response);
    return Padding(
      padding: const EdgeInsets.only(left: pagePaddingVal / 2 + 8, right: pagePaddingVal),
      child: Row(
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: Row(
                children: [
                  Transform.translate(
                    offset: const Offset(-8, 0),
                    child: const MongolText(
                      'ᠪᠦᠬᠦ ᠳᠠᠭᠤᠤ',
                      style: TextStyle(
                        fontFamily: 'Baiti',
                        //fontFamily: 'MongolianScript',
                        fontSize: 36,
                      ),
                    ),
                  ),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: BlurHashImageView(
                        hash: response.menus.songs.hash,
                        url: response.menus.songs.image,
                        onPressed: () => context.read<AppModel>().changeTab(AppModel.tabSongs),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          w12(),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1.3,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1.3,
                          child: Row(
                            children: [
                              const MongolText(
                                //'ᠳᠠᠭᠤᠴᠢᠨ',
                                'ᠳᠠᠭᠤᠴᠢᠳ',
                                style: TextStyle(
                                  //fontFamily: 'MongolianScript',
                                  fontFamily: 'Baiti',
                                  fontSize: 22,
                                ),
                              ),
                              Expanded(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: BlurHashImageView(
                                    hash: response.menus.singers.hash,
                                    url: response.menus.singers.image,
                                    onPressed: () => context.read<AppModel>().changeTab(AppModel.tabSingers),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      w12(),
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1.3,
                          child: Row(
                            children: [
                              const MongolText(
                                //'ᠬᠠᠳᠠᠭᠠᠯᠠᠭᠰᠠᠨ',
                                'ᠮᠢᠨᠦ ᠳᠠᠭᠤᠤ',
                                style: TextStyle(
                                  fontFamily: 'Baiti',
                                  fontSize: 22,
                                ),
                              ),
                              Expanded(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: BlurHashImageView(
                                    hash: response.menus.saved.hash,
                                    url: response.menus.saved.image,
                                    onPressed: () => context.read<AppModel>().changeTab(AppModel.tabSaved),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  h6(),
                  Row(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1.3,
                          child: Row(
                            children: [
                              const MongolText(
                                'ᠲᠥᠷᠦᠯ',
                                style: TextStyle(
                                  fontFamily: 'Baiti',
                                  fontSize: 22,
                                ),
                              ),
                              Expanded(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: BlurHashImageView(
                                    hash: response.menus.types.hash,
                                    url: response.menus.types.image,
                                    onPressed: () => context.read<AppModel>().changeTab(AppModel.tabTypes),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      w12(),
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1.3,
                          child: Row(
                            children: [
                              const MongolText(
                                //'ᠬᠠᠮᠲᠤᠯᠢᠭ',
                                'ᠪᠤᠰᠤᠳ',
                                style: TextStyle(
                                  fontFamily: 'Baiti',
                                  fontSize: 22,
                                ),
                              ),
                              Expanded(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: BlurHashImageView(
                                    hash: response.menus.products.hash,
                                    url: response.menus.products.image,
                                    onPressed: () => push(context, const ProductsPage()),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
