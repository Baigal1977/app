import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';
import 'package:http/http.dart' as http;

class _Model extends ChangeNotifier {
  final List<String> images;
  late Timer timer;
  int index = 0;

  Uint8List? image1, image2;

  CrossFadeState crossState = CrossFadeState.showFirst;

  _Model(this.images) {
    loadImage1(0);
    // loadImage2(1);
    // index = 1;

    timer = Timer.periodic(10.seconds, (timer) {
      index = (index + 1) % total;
      loadImage1(index);

      // if (index % 2 == 0) {
      //   loadImage1(index);
      // } else {
      //   loadImage2(index);
      // }
    });
  }

  int get total {
    return images.length;
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void loadImage1(int index) {
    http.readBytes(Uri.parse(images[index])).then((value) {
      image1 = value;
      crossState = CrossFadeState.showFirst;
      notifyListeners();
    });
  }

  void loadImage2(int index) {
    http.readBytes(Uri.parse(images[index])).then((value) {
      image2 = value;
      crossState = CrossFadeState.showSecond;
      notifyListeners();
    });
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
    final index = context.select((_Model v) => v.index);
    final image = context.select((_Model v) => v.image1);
    return Stack(
      children: [
        if (image != null)
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: 3.seconds,
              child: Container(
                key: ValueKey(index),
                decoration: BoxDecoration(image: DecorationImage(image: MemoryImage(image), fit: BoxFit.cover)),
              ),
            ),
          ),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: 1.seconds,
            child: _renderPageView(context),
          ),
        ),
        Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.4),
          ),
        ),
      ],
    );
  }

  Widget _renderPageView(BuildContext context) {
    final index = context.select((_Model v) => v.index);
    final image1 = context.select((_Model v) => v.image1);
    if (image1 == null) return Container();
    return Container(
      key: ValueKey(index),
      alignment: Alignment.center,
      child: Image.memory(image1, fit: BoxFit.cover),
    );
  }
}
