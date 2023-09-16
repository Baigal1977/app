import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class NewSongHeaderVertical extends StatefulWidget {
  const NewSongHeaderVertical(
    this.imageUrls,
    this.singerName,
    this.songName,
    this.playCount, {
    super.key,
    this.showLeading = true,
    this.author = '',
    this.composer = '',
  });

  final List<String> imageUrls;
  final String singerName;
  final String songName;
  final int playCount;
  final bool showLeading;
  final String author;
  final String composer;

  @override
  State<NewSongHeaderVertical> createState() => _NewSongHeaderVerticalState();
}

class _NewSongHeaderVerticalState extends State<NewSongHeaderVertical> {
  Timer? timerId;
  final _controller = PageController(keepPage: false);

  @override
  void initState() {
    super.initState();

    if (widget.imageUrls.length > 1) {
      timerId = Timer.periodic(5.seconds, (timer) {
        final page = _controller.page?.toInt() ?? 0;
        _controller.animateToPage(
          (page + 1) % widget.imageUrls.length,
          duration: 300.milliseconds,
          curve: Curves.fastOutSlowIn,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    return Stack(
      children: [
        Positioned.fill(
          child: PageView(
            controller: _controller,
            children: widget.imageUrls
                .map((e) => CachedNetworkImage(
                      imageUrl: e,
                      fit: BoxFit.cover,
                    ))
                .toList(),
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
        if (widget.showLeading)
          Positioned(
            left: 35,
            top: 20 + MediaQuery.of(context).padding.top,
            child: Row(
              children: [
                renderLeading(context),
              ],
            ),
          ),
        if (horizontal)
          Positioned(
            bottom: 55,
            left: 0,
            right: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.songName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontFamily: 'Mulish',
                    fontWeight: FontWeight.w800,
                  ),
                ),
                h12(),
                Text(
                  widget.singerName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontFamily: 'Mulish',
                  ),
                ),
                h12(),
                Text(
                  'Үг: ${widget.author}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Mulish',
                  ),
                ),
                h12(),
                Text(
                  'Ая: ${widget.composer}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'Mulish',
                  ),
                ),
              ],
            ),
          ),
        if (!horizontal)
          Align(
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MongolText(
                  widget.singerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontFamily: 'ClassicalMongolianDashitseden',
                  ),
                ),
                w20(),
                MongolText(
                  widget.songName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontFamily: 'ClassicalMongolianDashitseden',
                  ),
                ),
              ],
            ),
          ),
        Positioned(
          right: 35,
          bottom: 18,
          child: Row(
            children: [
              const HeroIcon(
                HeroIcons.microphone,
                color: Color(0xffa63de5),
                size: 18,
              ),
              w6(),
              Text(
                widget.playCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: 'Mulish',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
