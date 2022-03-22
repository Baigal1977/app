import 'package:flutter/material.dart';
import 'package:karaoke/helpers/navigation.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/pages/song.dart';
import 'package:mongol/mongol.dart';

class SongListItemView extends StatelessWidget {
  const SongListItemView({
    required this.id,
    required this.imageUrl,
    required this.name,
    Key? key,
  }) : super(key: key);

  final int id;
  final String imageUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => push(context, SongPage(id)),
      child: Container(
        padding: const EdgeInsets.all(pagePaddingVal / 2),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey, width: 0.1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.4),
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.circular(pagePaddingVal / 2),
                ),
              ),
            ),
            h12(),
            Expanded(
              child: MongolText(
                name,
                overflow: TextOverflow.fade,
                style: Theme.of(context).textTheme.bodyText2?.copyWith(fontFamily: 'MongolianScript'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
