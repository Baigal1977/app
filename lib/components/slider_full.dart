import 'dart:async';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';
import 'package:http/http.dart' as http;

class _Model extends ChangeNotifier {
  final List<String> images;
  late Timer timer;
  int index = 0;
  int bgIndex = 0;

  _Model(this.images) {
    timer = Timer.periodic(10.seconds, (timer) {
      index = (index + 1) % total;
      notifyListeners();

      Future.delayed(1.seconds, () {
        bgIndex = (bgIndex + 1) % total;
        notifyListeners();
      });
    });
  }

  int get total {
    return images.length;
  }

  String get image => images[index];

  String get bgImage => images[bgIndex];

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
      builder: (context, _) => _renderStack(context),
    );
  }

  Widget _renderStack(BuildContext context) {
    final index = context.select((_Model v) => v.bgIndex);
    final image = context.select((_Model v) => v.bgImage);
    return Stack(
      children: [
        // Positioned.fill(
        //   child: AnimatedSwitcher(
        //     duration: 3.seconds,
        //     child: Container(
        //       key: ValueKey(index),
        //       decoration: BoxDecoration(
        //         image: DecorationImage(
        //           image: CachedNetworkImageProvider(image),
        //           fit: BoxFit.cover,
        //         ),
        //       ),
        //     ),
        //   ),
        // ),
        // Positioned.fill(
        //   child: AnimatedSwitcher(
        //     duration: 1.seconds,
        //     child: _renderPageView(context),
        //   ),
        // ),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: 1.seconds,
            child: _renderPageViewNew(context),
          ),
        ),
        Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _renderPageView(BuildContext context) {
    final index = context.select((_Model v) => v.index);
    final image = context.select((_Model v) => v.image);
    return Container(
      key: ValueKey(index),
      child: CachedNetworkImage(
        imageUrl: image,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _renderPageViewNew(BuildContext context) {
    final index = context.select((_Model v) => v.index);
    final image = context.select((_Model v) => v.image);
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      key: ValueKey(index),
      child: CachedNetworkImage(
        imageUrl: image,
        fit: BoxFit.cover,
      ),
    );
  }
}
