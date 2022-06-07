import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  final List<String> images;
  late Timer timer;
  int index = 0;

  _Model(this.images) {
    timer = Timer.periodic(10.seconds, (timer) {
      index = (index + 1) % total;
      notifyListeners();
    });
  }

  int get total {
    return images.length;
  }

  String get image {
    return images[index % total];
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }
}

class BackgroundImageSlider extends StatelessWidget {
  const BackgroundImageSlider({
    Key? key,
    required this.images,
  }) : super(key: key);

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(images),
      builder: (context, _) => AnimatedSwitcher(
        duration: 2.seconds,
        child: _renderPageView(context),
      ),
    );
  }

  Widget _renderPageView(BuildContext context) {
    final index = context.select((_Model v) => v.index);
    final image = context.select((_Model v) => v.image);
    return Stack(
      key: ValueKey(index),
      children: [
        Positioned.fill(
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.65),
              BlendMode.darken,
            ),
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(image),
                  fit: BoxFit.cover,
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                child: Image.network(
                  image,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    return Image.network(
      image,
      key: ValueKey(index),
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      color: Colors.black.withOpacity(0.65),
      colorBlendMode: BlendMode.darken,
      fit: BoxFit.cover,
    );
  }
}
