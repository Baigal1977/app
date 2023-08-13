import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/header.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/google_fonts.dart';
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
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    return NewHeader(
      singerData.data.images.big,
      horizontal ? singerData.data.nameNew : singerData.data.name,
      singerData.data.songsCount,
    );
  }

  Widget _renderItem(
    BuildContext context,
    SingerDetailResponseDataSongs data,
    int index,
  ) {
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

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return SingleChildScrollView(
        child: Column(
          children: [
            _renderHeader(context),
            _renderSongList(context),
          ],
        ),
      );
    }

    return Column(
      children: [
        _renderHeader(context),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _renderSongList(context),
          ),
        ),
      ],
    );
  }

  Widget _renderSongList(BuildContext context) {
    final data = context.select((_Model v) => v.singerData.data.songs);
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (horizontal) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: data.asMap().entries.map((e) => _renderSongListItem(context, e.value, e.key)).toList(),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: data.asMap().entries.map((e) => _renderSongListItem(context, e.value, e.key)).toList(),
    );
  }

  Widget _renderSongListItem(
    BuildContext context,
    SingerDetailResponseDataSongs value,
    int key,
  ) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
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
                style: GoogleFonts.mulish(
                  color: const Color(0xfff2f4f7),
                  fontWeight: FontWeight.w800,
                ),
              ),
              w12(),
              Expanded(
                child: Text(
                  value.name,
                  style: GoogleFonts.mulish(
                    color: const Color(0xccf2f4f7),
                    fontSize: 12,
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

    return GestureDetector(
      onTap: () => push(context, SongPage(value.id)),
      behavior: HitTestBehavior.translucent,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '${key + 1}.',
              style: GoogleFonts.mulish(
                color: const Color(0xfff2f4f7),
                fontWeight: FontWeight.w800,
              ),
            ),
            h12(),
            Expanded(
              child: MongolText(
                value.nameScript,
                style: const TextStyle(
                  color: Color(0xfff2f4f7),
                  fontSize: 22,
                  fontFamily: 'ClassicalMongolianDashitseden',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
