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
    required this.direction,
  }) : super(key: key);

  final LyricEntry lyricEntry;
  final int position;
  final int start;
  final Axis direction;

  @override
  State<NewLyricsTextView> createState() => _NewLyricsTextViewState();
}

class _NewLyricsTextViewState extends State<NewLyricsTextView>
    with AnimationMixin {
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
    final pos = widget.position;
    final start = widget.start;
    final end = widget.start + widget.lyricEntry.duration;

    if (pos > end && _animationController.value != 1.0) {
      _animationController.animateTo(1.0, duration: 0.seconds);
    }

    if (pos < start || pos > end) {
      super.didUpdateWidget(oldWidget);
      return;
    }

    _animationController.play(
      duration: widget.lyricEntry.duration.milliseconds,
    );

    super.didUpdateWidget(oldWidget);
    return;

    final checkpoint = widget.position < widget.start ||
        _animationController.isAnimating ||
        _animationController.status == AnimationStatus.completed;

    if (checkpoint) {
      super.didUpdateWidget(oldWidget);
      return;
    }

    _animationController.play(
      duration: widget.lyricEntry.duration.milliseconds,
    );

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

    final whiteText = widget.direction == Axis.horizontal
        ? Text(
            widget.lyricEntry.text,
            style: style.copyWith(color: Colors.white),
          )
        : MongolText(
            widget.lyricEntry.text,
            style: style.copyWith(color: Colors.white),
          );

    final blackText = widget.direction == Axis.horizontal
        ? Text(
            widget.lyricEntry.text,
            style: style.copyWith(color: Colors.black),
          )
        : MongolText(
            widget.lyricEntry.text,
            style: style.copyWith(color: Colors.black),
          );

    if (widget.direction == Axis.horizontal) {
      return Stack(
        children: [
          Positioned(left: -1.5, child: blackText),
          Positioned(right: -1.5, child: blackText),
          Positioned(top: -1.5, child: blackText),
          Positioned(bottom: -1.5, child: blackText),
          Positioned.fill(
            child: Text(
              widget.lyricEntry.text,
              style: style.copyWith(color: Colors.white),
            ),
          ),
          Positioned(
            child: ClipRect(
              clipper: TextClipper(clipWidth: _animation.value),
              child: Stack(
                children: [
                  Positioned(left: -1.5, child: whiteText),
                  Positioned(right: -1.5, child: whiteText),
                  Positioned(top: -1.5, child: whiteText),
                  Positioned(bottom: -1.5, child: whiteText),
                  Positioned(
                    child: Text(
                      widget.lyricEntry.text,
                      style: style.copyWith(color: Colors.indigo),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        Positioned(left: -1.5, child: blackText),
        Positioned(right: -1.5, child: blackText),
        Positioned(top: -1.5, child: blackText),
        Positioned(bottom: -1.5, child: blackText),
        Positioned.fill(
          child: MongolText(
            widget.lyricEntry.text,
            style: style.copyWith(color: Colors.white),
          ),
        ),
        Positioned(
          child: ClipRect(
            clipper: TextClipper(clipHeight: _animation.value),
            child: Stack(
              children: [
                Positioned(left: -1.5, child: whiteText),
                Positioned(right: -1.5, child: whiteText),
                Positioned(top: -1.5, child: whiteText),
                Positioned(bottom: -1.5, child: whiteText),
                Positioned(
                  child: MongolText(
                    widget.lyricEntry.text,
                    style: style.copyWith(color: Colors.indigo),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
