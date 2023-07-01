import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:gerkaraoke/components/actions.dart';
import 'package:gerkaraoke/components/back_button.dart';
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
      extendBodyBehindAppBar: true,
      // appBar: PreferredSize(
      //   preferredSize: Size.fromHeight(
      //     40 + MediaQuery.of(context).padding.top,
      //   ), // Set this height
      //   child: Container(
      //     margin: EdgeInsets.only(
      //       top: MediaQuery.of(context).padding.top,
      //     ),
      //     child: Row(
      //       mainAxisAlignment: MainAxisAlignment.start,
      //       crossAxisAlignment: CrossAxisAlignment.start,
      //       children: [
      //         w36(),
      //         renderLeading(context),
      //         const Spacer(),
      //         renderLeading(context),
      //         w36(),
      //       ],
      //     ),
      //   ),
      // ),
      // appBar: AppBar(
      //   leading: null,
      //   //toolbarHeight: 40 + MediaQuery.of(context).padding.top,
      //   flexibleSpace: Container(
      //     color: Colors.orange,
      //     child: const Row(
      //       children: [
      //         Text('One'),
      //         Text('Two'),
      //         Text('Three'),
      //         Text('Four'),
      //       ],
      //     ),
      //   ),
      // ),
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   elevation: 0,
      //   centerTitle: true,
      //   leading: renderLeading(context),
      //   actions: navActions(context),
      // ),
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
      aspectRatio: 1,
      child: Stack(
        children: [
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: singerData.data.images.big,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 35,
            top: 20 + MediaQuery.of(context).padding.top,
            child: Row(
              children: [
                renderLeading(context),
              ],
            ),
          ),
          Positioned(
            left: 35,
            bottom: 15,
            right: 35,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    singerData.data.nameNew,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontFamily: 'Mulish',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const HeroIcon(
                  HeroIcons.musicNote,
                  color: Color(0xffa63de5),
                  size: 18,
                ),
                w6(),
                Text(
                  singerData.data.songsCount.toString(),
                  style: const TextStyle(
                    color: Color(0xfff2f4f7),
                    fontSize: 16,
                    fontFamily: 'Mulish',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return AspectRatio(
      aspectRatio: 1.2,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              singerData.data.images.small,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: const Color(0xff1a1f4a).withOpacity(0.8),
            ),
          ),
          // Positioned(
          //   top: MediaQuery.of(context).padding.top / 2 + (Platform.isAndroid ? pagePaddingVal : 0),
          //   left: pagePaddingVal / 2,
          //   child: IconButton(
          //     onPressed: () => pop(context),
          //     icon: const HeroIcon(
          //       HeroIcons.arrowLeft,
          //       size: 24,
          //       solid: true,
          //       color: Color(0xff5c6bef),
          //     ),
          //   ),
          // ),
          // Positioned(
          //   top: MediaQuery.of(context).padding.top / 2 + (Platform.isAndroid ? pagePaddingVal : 0),
          //   right: pagePaddingVal / 2,
          //   child: const RightActions(),
          // ),
          Align(
            alignment: Alignment.center,
            child: Container(
              margin: const EdgeInsets.only(top: 180 / 3),
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(pagePaddingVal / 2),
                image: DecorationImage(
                  image:
                      CachedNetworkImageProvider(singerData.data.images.small),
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

  Widget _renderItem(
      BuildContext context, SingerDetailResponseDataSongs data, int index) {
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
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            h12(),
            Expanded(
              child: MongolText(
                data.nameScript,
                overflow: TextOverflow.fade,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontFamily: 'MongolianScript',
                      fontSize: 16,
                    ),
              ),
            ),
            h12(),
            const HeroIcon(
              HeroIcons.play,
              color: Color(0xff5cc3d5),
            ),
            h36(),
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
      decoration: const BoxDecoration(
        color: Color(0xff4152e9),
      ),
      child: Row(
        children: [
          _renderNavItem(context, index == 0, 0, HeroIcons.musicNote),
          _renderNavItem(context, index == 1, 1, HeroIcons.bookOpen),
        ],
      ),
    );
  }

  Widget _renderNavItem(
    BuildContext context,
    bool isActive,
    int index,
    HeroIcons iconData,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => context.read<_Model>().selectTab(index),
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              HeroIcon(
                iconData,
                solid: false,
                size: 20,
                color: isActive ? Colors.white : const Color(0xff9ba5ff),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderInfo(BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);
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
                  color: isLight ? Colors.black : Colors.white,
                  fontFamily: 'MongolianScript',
                  fontSize: 14,
                ),
          ),
          w12(),
          MongolText(
            data.data.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isLight ? Colors.black : Colors.white,
                  fontFamily: 'MongolianScript',
                  fontSize: 18,
                ),
          ),
        ],
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    return SingleChildScrollView(
      child: Column(
        children: [
          _renderHeader(context),
          _renderSongList(context),
        ],
      ),
    );

    return Column(
      children: [
        _renderHeader(context),
        _renderNavigation(context),
        _renderContent(context),
      ],
    );
  }

  Widget _renderSongList(BuildContext context) {
    final data = context.select((_Model v) => v.singerData.data.songs);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: data
            .asMap()
            .entries
            .map((e) => _renderSongListItem(context, e.value, e.key))
            .toList(),
      ),
    );
  }

  Widget _renderSongListItem(
    BuildContext context,
    SingerDetailResponseDataSongs value,
    int key,
  ) {
    return GestureDetector(
      onTap: () => push(context, SongPage(value.id)),
      behavior: HitTestBehavior.translucent,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${key + 1}.',
              style: const TextStyle(
                color: Color(0xfff2f4f7),
                fontFamily: 'Mulish',
                fontWeight: FontWeight.w800,
              ),
            ),
            w12(),
            Expanded(
              child: Text(
                value.name,
                style: const TextStyle(
                  color: Color(0xccf2f4f7),
                  fontSize: 12,
                  fontFamily: 'Mulish',
                ),
              ),
            ),
            w12(),
            const HeroIcon(HeroIcons.play),
          ],
        ),
      ),
    );
  }
}
