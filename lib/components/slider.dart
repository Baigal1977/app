import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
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
  int index = 0;

  _Model() {
    controller.addListener(() {
      index = (controller.page?.toInt() ?? 0);
      notifyListeners();
    });

    timer = Timer.periodic(5.seconds, (timer) {
      if (controller.page == null) return;

      if (controller.position.pixels >= controller.position.maxScrollExtent) {
        controller.animateToPage(
          0,
          duration: 2.milliseconds,
          curve: Curves.linear,
        );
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
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => Column(
        children: [
          AspectRatio(
            aspectRatio: aspectRatio ?? 2.18,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                ),
                child: _renderPageView(context),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _renderBullets(context),
        ],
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
            child: CachedNetworkImage(
              imageUrl: images[index % images.length].url,
              fit: BoxFit.cover,
              placeholder: (context, url) => SpinKitChasingDots(
                color: Colors.grey.withOpacity(0.8),
                size: 24,
              ),
              errorWidget: (context, err, stackTrace) => Container(),
            ),
          ),
        ],
      ),
      itemCount: images.length * 100,
    );
  }

  Widget _renderBullets(BuildContext context) {
    final index = context.select((_Model v) => v.index);
    return Wrap(
      runSpacing: 4,
      spacing: 4,
      children: images
          .asMap()
          .entries
          .map((e) => Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: e.key == index % images.length
                      ? const Color(0xffa63de5)
                      : const Color(0x14ffffff),
                  borderRadius: BorderRadius.circular(12),
                ),
              ))
          .toList(),
    );
  }
}
