import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:heroicons/heroicons.dart';

class NewSongHeader extends StatelessWidget {
  const NewSongHeader(
    this.imageUrl,
    this.singerName,
    this.songName,
    this.playCount, {
    super.key,
  });

  final String imageUrl;
  final String singerName;
  final String songName;
  final int playCount;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 393 / 500,
      child: Stack(
        children: [
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: imageUrl,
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
            bottom: 55,
            left: 0,
            right: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  songName,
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
                  singerName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontFamily: 'Mulish',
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
                  playCount.toString(),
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
      ),
    );
  }
}
