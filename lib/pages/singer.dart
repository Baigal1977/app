import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/header.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:google_fonts/google_fonts.dart';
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
      aspectRatio: 0.85,
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return Column(
        children: [
          _renderHeader(context),
          Expanded(
            child: _renderSongList(context),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _renderHeader(context),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26),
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
      // `horizontal` is captured here so `_renderSongListItem` doesn't need to
      // call `context.select` inside the sliver — that's forbidden and crashes
      // with "Tried to use context.select inside a SliverList".
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
        itemCount: data.length,
        separatorBuilder: (_, __) =>
            const Divider(color: Color(0x1affffff), height: 1),
        itemBuilder: (context, idx) =>
            _renderSongListItem(context, data[idx], idx, horizontal: true),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: data
          .asMap()
          .entries
          .map((e) => _renderSongListItem(context, e.value, e.key,
              horizontal: false))
          .toList(),
    );
  }

  Widget _renderSongListItem(
    BuildContext context,
    SingerDetailResponseDataSongs value,
    int key, {
    required bool horizontal,
  }) {
    if (horizontal) {
      final title = value.name.isNotEmpty ? value.name : value.nameScript;
      return InkWell(
        onTap: () => push(context, SongPage(value.id, ref: id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '${key + 1}.',
                  style: GoogleFonts.mulish(
                    color: const Color(0xfff2f4f7),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.mulish(
                    color: const Color(0xfff2f4f7),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _renderPlayCircle(),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => push(context, SongPage(value.id, ref: id)),
      behavior: HitTestBehavior.translucent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            h12(),
            _renderPlayCircle(),
          ],
        ),
      ),
    );
  }

  Widget _renderPlayCircle() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: const Padding(
        padding: EdgeInsets.only(left: 2),
        child: Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}
