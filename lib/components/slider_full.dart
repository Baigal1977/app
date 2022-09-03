import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  final List<String> images;
  late Timer timer;
  int index = 0;
  int oldIndex = 0;

  _Model(this.images) {
    timer = Timer.periodic(10.seconds, (timer) {
      oldIndex = index;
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

  String get oldImage {
    return images[oldIndex % total];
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

  // TODO:
  Widget _renderPageView(BuildContext context) {
    final index = context.select((_Model v) => v.index);
    final image = context.select((_Model v) => v.image);
    final images = context.select((_Model v) => v.images);
    return Stack(
      children: images
          .asMap()
          .entries
          .map((e) => Positioned.fill(
                child: AnimatedOpacity(
                  opacity: e.key == index ? 1.0 : 0.0,
                  duration: e.key == index ? 1.seconds : 3.seconds,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(0.4),
                      BlendMode.darken,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: CachedNetworkImageProvider(image),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                        child: CachedNetworkImage(imageUrl: image),
                      ),
                    ),
                  ),
                ),
              ))
          .toList(),
    );

    return Stack(
      key: ValueKey(index),
      children: [
        Positioned.fill(
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.3),
              BlendMode.darken,
            ),
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  //image: CachedNetworkImageProvider(image),
                  image: NetworkImage(
                    image,
                  ),
                  fit: BoxFit.cover,
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                // child: CachedNetworkImage(
                //   imageUrl: image,
                //   placeholder: (context, url) {
                //     return Image.network(oldImage);
                //   },
                // ),
                // child: FadeInImage.memoryNetwork(
                //   placeholder: placeholder,
                //   image: image,
                // ),
                child: Image.network(
                  image,
                  // loadingBuilder: (context, widget, chunk) {
                  //   return Image.network(oldImage);
                  // },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
