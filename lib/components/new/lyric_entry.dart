import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/lyric_text.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:gerkaraoke/helpers/ext.dart';

class NewLyricEntry extends StatefulWidget {
  const NewLyricEntry(
    this.entry,
    this.start,
    this.current, {
    required this.vertical,
    super.key,
  });

  final LyricEntry entry;
  final int start;
  final Duration current;

  /// Vertical Mongol-bichig rendering — set per song, not per app mode.
  final bool vertical;

  @override
  State<NewLyricEntry> createState() => _NewLyricEntryState();
}

class _NewLyricEntryState extends State<NewLyricEntry> with AnimationMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  final styleVertical = const TextStyle(fontSize: 60, fontFamily: 'Baiti');
  final styleHorizontal = const TextStyle(fontSize: 60);

  @override
  void initState() {
    _animationController = createController();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);

    super.initState();
  }

  @override
  void didUpdateWidget(covariant NewLyricEntry oldWidget) {
    if (_animationController.isAnimating) {
      return super.didUpdateWidget(oldWidget);
    }

    final p = widget.current.inMilliseconds;
    final s = widget.start;
    final e = widget.start + widget.entry.duration;
    if (p >= s && p <= e) {
      _animationController.animateTo(
        1.0,
        duration: widget.entry.duration.milliseconds,
      );
      return super.didUpdateWidget(oldWidget);
    }

    if (p > e) {
      _animationController.animateTo(1.0, duration: 0.seconds);
      return super.didUpdateWidget(oldWidget);
    }

    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = !widget.vertical;
    final style = horizontal ? styleHorizontal : styleVertical;

    double o = 0.8;
    if (!horizontal) {
      o = 1.5;

      final whiteText = MongolText(
        widget.entry.text,
        style: style.copyWith(
          color: Colors.white,
          shadows: [
            Shadow(offset: Offset(-o, -o), color: Colors.indigo),
            Shadow(offset: Offset(o, -o), color: Colors.indigo),
            Shadow(offset: Offset(o, o), color: Colors.indigo),
            Shadow(offset: Offset(-o, o), color: Colors.indigo),
          ],
        ),
      );

      final blackText = MongolText(
        widget.entry.text,
        style: style.copyWith(
          color: Colors.indigo,
          shadows: [
            Shadow(offset: Offset(-o, -o), color: Colors.white),
            Shadow(offset: Offset(o, -o), color: Colors.white),
            Shadow(offset: Offset(o, o), color: Colors.white),
            Shadow(offset: Offset(-o, o), color: Colors.white),
          ],
        ),
      );

      return SizedBox(
        child: Stack(
          children: [
            whiteText,
            ClipRect(
              clipper: TextClipper(clipHeight: _animation.value),
              child: blackText,
            ),
          ],
        ),
      );
    }

    final whiteText = Text(
      widget.entry.text,
      style: style.copyWith(
        color: Colors.white,
        fontSize: 32,
        shadows: [
          Shadow(offset: Offset(-o, -o), color: Colors.indigo),
          Shadow(offset: Offset(o, -o), color: Colors.indigo),
          Shadow(offset: Offset(o, o), color: Colors.indigo),
          Shadow(offset: Offset(-o, o), color: Colors.indigo),
        ],
      ),
    );

    final blackText = Text(
      widget.entry.text,
      style: style.copyWith(
        color: Colors.indigo,
        fontSize: 32,
        shadows: [
          Shadow(offset: Offset(-o, -o), color: Colors.white),
          Shadow(offset: Offset(o, -o), color: Colors.white),
          Shadow(offset: Offset(o, o), color: Colors.white),
          Shadow(offset: Offset(-o, o), color: Colors.white),
        ],
      ),
    );

    return SizedBox(
      child: Stack(
        children: [
          whiteText,
          ClipRect(
            clipper: TextClipper(clipWidth: _animation.value),
            child: blackText,
          ),
        ],
      ),
    );
  }
}
