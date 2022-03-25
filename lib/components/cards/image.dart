import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:mongol/mongol.dart';

class CardImageView extends StatelessWidget {
  const CardImageView({
    Key? key,
    this.width = double.infinity,
    this.singerName,
    required this.name,
    required this.imageUrl,
    required this.hash,
  }) : super(key: key);

  final double width;
  final String name, imageUrl;
  final String? singerName;
  final String hash;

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
                    child: Image.network(imageUrl, fit: BoxFit.contain),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
