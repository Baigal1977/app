import 'package:flutter/material.dart';
import 'package:mongol/mongol.dart';

class CardImageView extends StatelessWidget {
  const CardImageView({
    Key? key,
    this.width = double.infinity,
    required this.name,
    required this.singerName,
    required this.imageUrl,
  }) : super(key: key);

  final double width;
  final String name, singerName, imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MongolText(singerName, style: Theme.of(context).textTheme.caption),
          MongolText(name, style: Theme.of(context).textTheme.bodyText1),
          const SizedBox(width: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              imageUrl,
              width: width / 2,
              height: width,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );

    return SizedBox(
      width: width,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MongolText('Duuchin', style: Theme.of(context).textTheme.caption),
              MongolText('Duunii ner', style: Theme.of(context).textTheme.bodyText1),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  'https://i.pinimg.com/originals/ed/44/5a/ed445a257f6f4f2929e02864c0511503.jpg',
                  width: width / 2,
                  height: width,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
