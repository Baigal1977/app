import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  PageController controller = PageController();
  late Timer timer;

  _Model() {
    timer = Timer.periodic(5.seconds, (timer) {
      if (controller.page == null) return;

      if (controller.position.pixels >= controller.position.maxScrollExtent) {
        controller.animateToPage(0, duration: 2.milliseconds, curve: Curves.linear);
        return;
      }

      final nextPage = (controller.page ?? 0.0) + 1.0;
      controller.animateToPage(
        nextPage.toInt(),
        duration: 300.milliseconds,
        curve: Curves.fastOutSlowIn,
      );
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }
}

class ImageSliderView extends StatelessWidget {
  const ImageSliderView({
    Key? key,
    required this.images,
    this.aspectRatio,
  }) : super(key: key);

  final double? aspectRatio;
  final List<HomeSlider> images;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio ?? 3.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(pagePaddingVal / 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(pagePaddingVal / 2),
          child: ChangeNotifierProvider(
            create: (_) => _Model(),
            builder: (context, _) => _renderPageView(context),
          ),
        ),
      ),
    );
  }

  Widget _renderPageView(BuildContext context) {
    final controller = context.read<_Model>().controller;
    return PageView.builder(
      controller: controller,
      itemBuilder: (context, index) => Stack(
        children: [
          Positioned.fill(
            child: BlurHash(hash: images[index % images.length].hash),
          ),
          Positioned.fill(
            child: Image.network(
              images[index % images.length].url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, event) {
                if (event == null) return child;
                return SpinKitChasingDots(
                  color: Colors.grey.withOpacity(0.8),
                  size: 24,
                );
              },
              errorBuilder: (context, err, stackTrace) => Container(),
            ),
          ),
        ],
      ),
      itemCount: images.length * 100,
    );
  }
}
