import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

/// The app's standard blurred backdrop (unchanged everywhere): a single static
/// image, heavily blurred and lightly dimmed.
class BackgroundImage extends StatelessWidget {
  const BackgroundImage({Key? key, required this.child}) : super(key: key);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Transform.scale(
            scale: 1.2,
            child: Image.asset('assets/img/background.png'),
          ),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22.0, sigmaY: 22.0),
            child: Container(
              color: Colors.black.withOpacity(0.1),
            ),
          ),
        ),
        Positioned(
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

const _sceneryBackgrounds = <String>[
  'assets/img/backgrounds/bg1.jpg',
  'assets/img/backgrounds/bg2.jpg',
  'assets/img/backgrounds/bg3.jpg',
  'assets/img/backgrounds/bg4.jpg',
  'assets/img/backgrounds/bg5.jpg',
  'assets/img/backgrounds/bg6.jpg',
  'assets/img/backgrounds/bg7.jpg',
  'assets/img/backgrounds/bg8.jpg',
];

/// Background-only scenery backdrop for the player's lyrics phase. Cross-fades
/// to a new random scenery image every 10 seconds, heavily blurred and dimmed
/// so the white lyrics stay readable.
class LyricsBackground extends StatefulWidget {
  const LyricsBackground({Key? key}) : super(key: key);

  @override
  State<LyricsBackground> createState() => _LyricsBackgroundState();
}

class _LyricsBackgroundState extends State<LyricsBackground> {
  final _rng = Random();
  late int _index = _rng.nextInt(_sceneryBackgrounds.length);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(() {
        var next = _rng.nextInt(_sceneryBackgrounds.length);
        if (_sceneryBackgrounds.length > 1 && next == _index) {
          next = (next + 1) % _sceneryBackgrounds.length;
        }
        _index = next;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            child: Transform.scale(
              key: ValueKey(_index),
              scale: 1.2,
              // cacheWidth: the raw jpgs are 2-8MB (several thousand px wide);
              // decoded full-size they blow past the image cache limit and get
              // disposed mid-crossfade ("Cannot clone a disposed image").
              // Decoding at ~screen width fixes that and saves memory. The
              // heavy blur on top hides any resolution loss.
              child: Image.asset(
                _sceneryBackgrounds[_index],
                fit: BoxFit.cover,
                cacheWidth: 1200,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
            child: Container(
              color: Colors.black.withOpacity(0.55),
            ),
          ),
        ),
      ],
    );
  }
}
