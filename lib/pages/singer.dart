import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:heroicons/heroicons.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/singer/singer_detail.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  final int id;
  bool loading = true;
  int selectedIndex = 0;

  late SingerDetailResponse singerData;

  _Model(this.id) {
    final api = service<ApiService>();
    api.singerDetail(id).then((value) {
      singerData = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }

  void selectTab(int e) {
    selectedIndex = e;
    notifyListeners();
  }
}

class SingerPage extends StatelessWidget {
  const SingerPage(this.id, {Key? key}) : super(key: key);

  final int id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ChangeNotifierProvider(
        create: (_) => _Model(id),
        builder: (context, _) => BackgroundImage(
          child: _renderBody(context),
        ),
      ),
    );
  }

  Widget _renderHeader(BuildContext context) {
    final singerData = context.select((_Model v) => v.singerData);
    return AspectRatio(
      aspectRatio: 2 / 1,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
              child: BlurHash(hash: singerData.data.blurHash.big),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(pagePaddingVal / 2),
                image: DecorationImage(
                  image: CachedNetworkImageProvider(singerData.data.images.small),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 2),
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderScrollView(BuildContext context) {
    final data = context.select((_Model v) => v.singerData.data.songs);
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemBuilder: (context, index) => _renderItem(context, data[index], index),
      itemCount: data.length,
    );
  }

  Widget _renderItem(BuildContext context, SingerDetailResponseDataSongs data, int index) {
    return InkWell(
      onTap: () => push(context, SongPage(data.id, ref: id)),
      child: Padding(
        padding: pagePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${index + 1}',
              style: Theme.of(context).textTheme.caption?.copyWith(fontFamily: 'MongolianScript'),
            ),
            h12(),
            Expanded(
              child: MongolText(
                data.nameScript,
                overflow: TextOverflow.fade,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _renderContent(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Expanded(child: Loading());

    final index = context.select((_Model v) => v.selectedIndex);
    return Expanded(
      child: IndexedStack(
        index: index,
        children: [
          _renderScrollView(context),
          _renderInfo(context),
        ],
      ),
    );
  }

  Widget _renderNavigation(BuildContext context) {
    final index = context.select((_Model v) => v.selectedIndex);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(width: 1, color: Colors.grey.withOpacity(0.2))),
      ),
      child: Row(
        children: [
          _renderNavItem(context, index == 0, 0, HeroIcons.musicNote),
          _renderNavItem(context, index == 1, 1, HeroIcons.informationCircle),
        ],
      ),
    );
  }

  Widget _renderNavItem(BuildContext context, bool isActive, int index, HeroIcons iconData) {
    final isLight = context.select((AppModel v) => v.isLight);

    return Expanded(
      child: InkWell(
        onTap: () => context.read<_Model>().selectTab(index),
        child: Container(
          height: 48,
          color: Colors.grey.withOpacity(isActive ? 0.2 : 0),
          child: Opacity(
            opacity: isActive ? 1 : 0.5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HeroIcon(
                  iconData,
                  solid: true,
                  size: 20,
                  color: isLight ? const Color(0xff5c6bef) : Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _renderInfo(BuildContext context) {
    final data = context.select((_Model v) => v.singerData);
    return Padding(
      padding: pagePadding(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MongolText(
            'ᠨᠡᠷᠡ',
            style: Theme.of(context).textTheme.caption?.copyWith(
                  fontFamily: 'MongolianScript',
                ),
          ),
          w12(),
          MongolText(
            data.data.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontFamily: 'MongolianScript',
                ),
          ),
        ],
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    return Column(
      children: [
        _renderHeader(context),
        _renderNavigation(context),
        _renderContent(context),
      ],
    );
  }
}
