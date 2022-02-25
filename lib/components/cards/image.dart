import 'package:flutter/material.dart';
import 'package:mongol/mongol.dart';

class CardImageView extends StatelessWidget {
  const CardImageView({
    Key? key,
    this.width = double.infinity,
  }) : super(key: key);

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              'https://i.pinimg.com/originals/ed/44/5a/ed445a257f6f4f2929e02864c0511503.jpg',
              width: width,
              height: width,
              fit: BoxFit.cover,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MongolText('Duuchin', style: Theme.of(context).textTheme.caption),
              MongolText('Duunii ner', style: Theme.of(context).textTheme.bodyText1),
            ],
          ),
        ],
      ),
    );
  }
}
