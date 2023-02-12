import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:provider/provider.dart';

class BackgroundImage extends StatelessWidget {
  const BackgroundImage({Key? key, required this.child}) : super(key: key);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);

    return Stack(
      children: [
        Positioned.fill(
          child: Transform.scale(
            scale: 1.2,
            child: Image.asset('assets/img/home_background.png'),
          ),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22.0, sigmaY: 22.0),
            child: Container(
              color: Colors.black.withOpacity(0.1), //isLight ? 0.1 : 0.1
            ),
          ),
        ),
        Positioned(
          //top: MediaQuery.of(context).padding.top,
          top: 0,
          left: 0,
          right: 0,
          bottom: 0,
          child: child,
        ),
      ],
    );
  }
}
