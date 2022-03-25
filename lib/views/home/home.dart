import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:karaoke/components/cards/image.dart';
import 'package:karaoke/helpers/navigation.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/pages/singer.dart';
import 'package:karaoke/pages/song.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/home.dart';
import 'package:karaoke/views/divider.dart';
import 'package:karaoke/views/loading.dart';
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

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          h24(),
          _renderSlider(context),
          const DividerView(),
          _renderSection1(context),
          const DividerView(),
          _renderSection2(context),
          const DividerView(),
          _renderSection3(context),
          const DividerView(),
          _renderSlider(context),
          h24(),
        ],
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
          _renderHeader('ᠰᠢᠨ᠎ᠡ', context),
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
          _renderHeader('ᠶᠡᠬᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ', context),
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
    return AspectRatio(
      aspectRatio: 2,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(pagePaddingVal / 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(pagePaddingVal / 2),
          child: PageView.builder(
            itemBuilder: (context, index) => Image.network(
              response.sliders[index],
              fit: BoxFit.cover,
              loadingBuilder: (context, child, event) {
                if (event == null) return child;
                return SpinKitChasingDots(
                  color: Colors.grey.withOpacity(0.8),
                  size: 24,
                );
              },
              errorBuilder: (context, err, stackTrace) => Container(),
            ),
            itemCount: response.sliders.length,
          ),
        ),
      ),
    );
  }
}
