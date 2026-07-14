import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';

class SongListItemView extends StatelessWidget {
  const SongListItemView({
    required this.id,
    required this.imageUrl,
    required this.name,
    this.onPressed,
    this.index,
    Key? key,
  }) : super(key: key);

  final int id;
  final String imageUrl;
  final String name;
  final Function()? onPressed;
  final int? index;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (onPressed != null) {
          onPressed?.call();
        } else {
          push(context, SongPage(id));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(pagePaddingVal / 2),
        // decoration: BoxDecoration(
        //   border: Border.all(color: Colors.grey, width: 0.1),
        // ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (index != null) ...[
              Text('$index'),
              h12(),
            ],
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.4),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(imageUrl),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.circular(pagePaddingVal),
                ),
              ),
            ),
            h12(),
            Expanded(
              child: MongolText(
                name,
                overflow: TextOverflow.fade,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'MongolianScript',
                      fontSize: 18,
                    ),
              ),
            ),
            h12(),
            const HeroIcon(
              HeroIcons.play,
              color: Color(0xff5cc3d5),
            ),
          ],
        ),
      ),
    );
  }
}
