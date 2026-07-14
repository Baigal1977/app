import 'package:flutter/material.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';

import '../helpers/ui.dart';

class CardImageViewNew extends StatelessWidget {
  const CardImageViewNew(this.e, {Key? key}) : super(key: key);

  final HomeSong e;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _renderImage(context),
        h6(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const HeroIcon(HeroIcons.heart, style: HeroIconStyle.solid, color: Colors.red, size: 14),
            Text(
              '${e.playCount}',
              style: const TextStyle(
                color: Color(0xff5c6bef),
                fontSize: 12,
              ),
            )
          ],
        ),
        h12(),
      ],
    );
  }

  Widget _renderImage(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.5,
      child: Container(
        padding: const EdgeInsets.all(6).copyWith(right: 12),
        decoration: BoxDecoration(
          color: const Color(0xff111423),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            MongolText(
              e.singers.first.nameScript,
              style: const TextStyle(
                color: Color(0xff5c6bef),
                fontSize: 14,
                fontFamily: 'MongolianScript',
                overflow: TextOverflow.fade,
              ),
              maxLines: 1,
            ),
            w6(),
            MongolText(
              e.nameScript,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: 'MongolianScript',
                overflow: TextOverflow.fade,
              ),
              maxLines: 1,
            ),
            w12(),
            const Spacer(),
            CircleAvatar(
              radius: (MediaQuery.of(context).size.width - pagePaddingVal * 2 - 25 - 12) / 12,
              backgroundImage: NetworkImage(e.singers.first.smallImageUrl),
            ),
          ],
        ),
      ),
    );
  }
}
