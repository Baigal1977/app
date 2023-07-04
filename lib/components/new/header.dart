import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class NewHeader extends StatelessWidget {
  const NewHeader(
    this.imageUrl,
    this.name,
    this.count, {
    super.key,
    this.aspectRatio = 1.0,
  });

  final String imageUrl;
  final String name;
  final int count;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    return AspectRatio(
      aspectRatio: aspectRatio,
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
            left: 35,
            bottom: 15,
            right: 35,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: horizontal
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: horizontal
                      ? Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontFamily: 'Mulish',
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : MongolText(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontFamily: 'ClassicalMongolianDashitseden',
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
                  count.toString(),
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
  }
}
