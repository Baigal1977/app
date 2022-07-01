import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/lyric_text.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:mongol/mongol.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:supercharged/supercharged.dart';

class NewLyricsTextView extends StatefulWidget {
  const NewLyricsTextView({
    Key? key,
    required this.lyricEntry,
    required this.position,
    required this.start,
  }) : super(key: key);

  final LyricEntry lyricEntry;
  final int position;
  final int start;

  @override
  State<NewLyricsTextView> createState() => _NewLyricsTextViewState();
}

class _NewLyricsTextViewState extends State<NewLyricsTextView> with AnimationMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    _animationController = createController();
    _animation = 0.0.tweenTo(1.0).animate(_animationController);

    super.initState();
  }

  @override
  void didUpdateWidget(covariant NewLyricsTextView oldWidget) {
    if (widget.position < widget.start ||
        _animationController.isAnimating ||
        _animationController.status == AnimationStatus.completed) {
      super.didUpdateWidget(oldWidget);
      return;
    }

    _animationController.play(duration: widget.lyricEntry.duration.milliseconds);

    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    final paintBlack = Paint();
    paintBlack.style = PaintingStyle.stroke;
    paintBlack.strokeWidth = 4;
    paintBlack.color = Colors.black;

    final paintWhite = Paint();
    paintWhite.style = PaintingStyle.stroke;
    paintWhite.strokeWidth = 4;
    paintWhite.color = Colors.white;

    const style = TextStyle(fontSize: 60, fontFamily: 'Baiti');

    return Stack(
      children: [
        Positioned(
          child: MongolText(widget.lyricEntry.text, style: style.copyWith(foreground: paintBlack)),
        ),
        Positioned(
          child: MongolText(
            widget.lyricEntry.text,
            style: style.copyWith(color: Colors.white),
          ),
        ),
        Positioned(
          child: ClipRect(
            clipper: TextClipper(clipHeight: _animation.value),
            child: MongolText(
              widget.lyricEntry.text,
              style: style.copyWith(foreground: paintWhite),
            ),
          ),
        ),
        Positioned(
          child: ClipRect(
            clipper: TextClipper(clipHeight: _animation.value),
            child: MongolText(
              widget.lyricEntry.text,
              style: style.copyWith(color: Colors.indigo),
            ),
          ),
        ),
      ],
    );
  }
}
