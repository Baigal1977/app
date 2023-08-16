import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/song_item.dart';
import 'package:gerkaraoke/components/new/song_item_vertical.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class SongListPage extends StatelessWidget {
  const SongListPage(
    this.title,
    this.titleVertical,
    this.data, {
    Key? key,
  }) : super(key: key);

  final String title;
  final String titleVertical;
  final List<HomeSong> data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + (Platform.isAndroid ? 26 : 0),
            left: 26,
          ),
          child: Row(
            children: [
              renderLeading(context),
            ],
          ),
        ),
      ),
      body: BackgroundImage(
        child: _renderBody(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 28 + MediaQuery.of(context).padding.top + (Platform.isAndroid ? 26 : 0)),
          h36(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: renderSlogan(),
          ),
          h6(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: renderTitle(title),
          ),
          h24(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top,
                left: 26,
                right: 26,
                bottom: MediaQuery.of(context).padding.bottom,
              ),
              child: _renderList(context),
            ),
          ),
        ],
      );

      return SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top,
          left: 26,
          right: 26,
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top),
            h36(),
            renderSlogan(),
            h6(),
            renderTitle(title),
            h36(),
            _renderList(context),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              h36(),
              h36(),
              h12(),
              MongolText(
                titleVertical,
                style: const TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xffffffff),
                  fontSize: 26,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
                textAlign: MongolTextAlign.center,
              ),
              h36(),
              const MongolText(
                "ᠳᠤᠷᠠᠲᠠᠢ ᠳ᠋ᠠᠭᠤ᠎ᠪᠠᠨ ᠰᠣᠨᠤᠰᠤᠭᠠᠳ᠂ ᠳᠤᠤᠯᠠ",
                style: TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xb2ffffff),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
                textAlign: MongolTextAlign.center,
              ),
            ],
          ),
          w26(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: 28 + MediaQuery.of(context).padding.top,
                bottom: 28 + MediaQuery.of(context).padding.bottom,
              ),
              child: _renderList(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderList(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    if (horizontal) {
      return Column(
        children: data.map((e) => NewSongItem(toParam(e))).toList(),
      );
    }

    return Wrap(
      runSpacing: 20,
      children: data.map((e) => NewSongItemVertical(toParam(e))).toList(),
    );
  }

  SongListResponseData toParam(HomeSong e) {
    return SongListResponseData(
      id: e.id,
      name: e.name,
      nameScript: e.nameScript,
      singers: e.singers
          .map((singerParam) => SongListSingerResponseData(
                id: singerParam.id,
                name: singerParam.name,
                nameScript: singerParam.nameScript,
                smallImageUrl: singerParam.smallImageUrl,
                songsCount: singerParam.songsCount,
              ))
          .toList(),
      viewCount: e.viewCount,
    );
  }
}
