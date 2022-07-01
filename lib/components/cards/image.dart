import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';

class CardImageView extends StatelessWidget {
  const CardImageView({
    Key? key,
    this.width = double.infinity,
    this.singerName,
    required this.name,
    required this.imageUrl,
    required this.hash,
    this.count = 0,
  }) : super(key: key);

  final double width;
  final String name, imageUrl;
  final String? singerName;
  final String hash;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (singerName != null)
            MongolText(
              singerName,
              style: Theme.of(context).textTheme.caption?.copyWith(fontFamily: 'MongolianScript'),
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
            ),
          MongolText(
            name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontFamily: 'MongolianScript'),
            maxLines: 1,
            overflow: TextOverflow.fade,
            softWrap: false,
          ),
          const SizedBox(width: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: BlurHash(
                      hash: hash,
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.contain),
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      margin: const EdgeInsets.only(right: 4, bottom: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Wrap(
                        children: [
                          const HeroIcon(HeroIcons.heart, solid: false, size: 14),
                          const SizedBox(width: 3),
                          Text(_getCountText(), style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getCountText() {
    if (count < 10000) {
      return count.toString();
    }

    if (count < 1000000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }

    if (count < 1000000000) {
      return '${(count / 1000000).toStringAsFixed(1)}m';
    }

    return '${(count / 1000000000).toStringAsFixed(1)}b';
  }
}
