import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class BlurImage extends StatelessWidget {
  const BlurImage(
    this.url,
    this.width,
    this.height, {
    Key? key,
    this.borderRadius = 0,
  }) : super(key: key);

  final String url;
  final double width, height, borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: CachedNetworkImageProvider(url),
            fit: BoxFit.cover,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
          child: CachedNetworkImage(imageUrl: url),
        ),
      ),
    );
  }
}
