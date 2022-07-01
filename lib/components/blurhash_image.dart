import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gerkaraoke/helpers/ui.dart';

class BlurHashImageView extends StatelessWidget {
  const BlurHashImageView({
    Key? key,
    required this.hash,
    required this.url,
    this.onPressed,
    this.borderRadius = pagePaddingVal / 2,
    this.boxFit = BoxFit.cover,
  }) : super(key: key);

  final String hash;
  final String url;
  final double borderRadius;
  final Function()? onPressed;
  final BoxFit boxFit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          Positioned.fill(child: BlurHash(hash: hash)),
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: url,
              fit: boxFit,
              placeholder: (context, url) => SpinKitChasingDots(
                color: Colors.grey.withOpacity(0.8),
                size: 24,
              ),
              errorWidget: (context, err, stackTrace) => Container(),
            ),
          ),
          if (onPressed != null)
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onPressed,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
