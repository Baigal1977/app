import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/blurhash_image.dart';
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
            _renderSection1(context),
            const DividerView(),
            _renderSection2(context),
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _renderHeader('ᠰᠢᠨ᠎ᠡ ᠳᠠᠭᠤᠤ ᠎ᠨᠤᠭᠤᠳ', context),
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
      padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
      child: Row(
        children: [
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
          w12(),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: Column(
                children: [
                  Row(
                    children: [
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
                      w12(),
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
                  h12(),
                  Row(
                    children: [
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
                      w12(),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
