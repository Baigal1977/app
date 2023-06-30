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
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

import '../../components/view_page.dart';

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
        ],
      ),
    );
  }

  Widget _renderSection1(BuildContext context) {
    final items = context.select((_Model v) => v.response.songs.latest);

    return Column(
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Шинээр нэмэгдсэн',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: 'Mulish',
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Бүгдийг үзэх',
              style: TextStyle(
                color: Color(0xfff2f4f7),
                fontFamily: 'Mulish',
                fontWeight: FontWeight.w700,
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

    return Column(
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Их дуулагдсан',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: 'Mulish',
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Бүгдийг үзэх',
              style: TextStyle(
                color: Color(0xfff2f4f7),
                fontFamily: 'Mulish',
                fontWeight: FontWeight.w700,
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
  }

  Widget _renderSlider(BuildContext context) {
    final response = context.select((_Model v) => v.response);
    return ImageSliderView(images: response.sliders);
  }

  Widget _renderMenuNew(BuildContext context) {
    final app = context.read<AppModel>();
    final response = context.select((_Model v) => v.response);

    return Row(
      children: [
        Expanded(
          child: AspectRatio(
            aspectRatio: 103 / 139,
            child: _renderMenuItemNew(
              context,
              'Бүх дуу',
              response.menus.songs.hash,
              response.menus.songs.image,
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
              'Хамтлаг\nдуучид',
              response.menus.singers.hash,
              response.menus.singers.image,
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
              'Aнгилал',
              response.menus.types.hash,
              response.menus.types.image,
              () => app.changeTab(AppModel.tabTypes),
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
    Function()? onPressed,
  ) {
    return Stack(
      children: [
        Positioned.fill(
          child: BlurHashImageView(
            hash: hash,
            url: image,
            borderRadius: 0,
            onPressed: onPressed,
          ),
        ),
        Positioned(
          left: 17,
          bottom: 24,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xfff2f4f7),
              fontFamily: 'Mulish',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _renderSectionSongNew(BuildContext context, HomeSong e) {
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
              Container(
                width: 130,
                height: 130,
                color: Colors.white.withOpacity(0.1),
                child: Image.network(
                  e.singers.first.smallImageUrl,
                  fit: BoxFit.cover,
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
                      style: const TextStyle(
                        color: Color(0xfff2f4f7),
                        fontFamily: 'Mulish',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const HeroIcon(
                    HeroIcons.microphone,
                    solid: true,
                    size: 16,
                    color: Color(0xffa63de5),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    e.playCount.toString(),
                    style: const TextStyle(
                      color: Color(0xfff2f4f7),
                      fontFamily: 'Mulish',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                e.name,
                style: const TextStyle(
                  color: Color(0xff808080),
                  fontSize: 12,
                  fontFamily: 'Mulish',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
