import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class NewSongHeader extends StatefulWidget {
  const NewSongHeader(
    this.imageUrls,
    this.singerName,
    this.songName,
    this.playCount, {
    this.trailing,
    super.key,
  });

  final List<String> imageUrls;
  final String singerName;
  final String songName;
  final int playCount;

  /// Optional widget shown to the left of the play-count (e.g. download icon).
  final Widget? trailing;

  @override
  State<NewSongHeader> createState() => _NewSongHeaderState();
}

class _NewSongHeaderState extends State<NewSongHeader> {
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
  void dispose() {
    timerId?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    return AspectRatio(
      aspectRatio: 393 / 500,
      child: Stack(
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
                    style: GoogleFonts.mulish(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  h12(),
                  Text(
                    widget.singerName,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.mulish(
                      color: Colors.white,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
          if (!horizontal)
            Positioned(
              left: 26,
              top: 26 + MediaQuery.of(context).padding.top,
              right: 26,
              bottom: 26,
              child: Align(
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    MongolText(
                      widget.songName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontFamily: 'ClassicalMongolianDashitseden',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    w20(),
                    MongolText(
                      widget.singerName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontFamily: 'ClassicalMongolianDashitseden',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 35,
            right: 35,
            bottom: 18,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Download on the far left, play-count on the far right.
                widget.trailing ?? const SizedBox.shrink(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HeroIcon(
                      HeroIcons.microphone,
                      color: Color(0xffa63de5),
                      size: 18,
                    ),
                    w6(),
                    Text(
                      widget.playCount.toString(),
                      style: GoogleFonts.mulish(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
