import 'dart:ui';

import 'package:flutter/material.dart';

class BlueImage extends StatelessWidget {
  const BlueImage(
    this.url,
    this.width,
    this.height, {
    Key? key,
  }) : super(key: key);

  final String url;
  final double width, height;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(url),
            fit: BoxFit.cover,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
          child: Image.network(url),
        ),
      ),
    );
  }
}
