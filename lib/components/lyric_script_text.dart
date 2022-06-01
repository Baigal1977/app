import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/lyric_text.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:mongol/mongol.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:supercharged/supercharged.dart';

class LyricScriptTextView extends StatefulWidget {
  const LyricScriptTextView(
    this.lyricEntry, {
    required this.start,
    required this.position,
    Key? key,
  }) : super(key: key);

  final LyricEntry lyricEntry;
  final Duration position;
  final int start;

  @override
  _LyricScriptTextViewState createState() => _LyricScriptTextViewState();
}

class _LyricScriptTextViewState extends State<LyricScriptTextView> with AnimationMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    _animationController = createController();
    _animation = 0.0.tweenTo(1.0).animate(_animationController);

    super.initState();
  }

  @override
  void didUpdateWidget(covariant LyricScriptTextView oldWidget) {
    if (widget.position.inMilliseconds < widget.start || _animationController.status == AnimationStatus.completed) {
      super.didUpdateWidget(oldWidget);
      return;
    }

    _animationController.play(
      duration: Duration(milliseconds: widget.lyricEntry.duration),
    );

    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    final paintBlue = Paint();
    paintBlue.style = PaintingStyle.stroke;
    paintBlue.strokeWidth = 2;
    paintBlue.color = Colors.indigo;

    final paintWhite = Paint();
    paintWhite.style = PaintingStyle.stroke;
    paintWhite.strokeWidth = 2;
    paintWhite.color = Colors.white;

    const style = TextStyle(
      fontSize: 56,
      fontFamily: 'Baiti',
    );

    return Stack(
      children: [
        Positioned(
          child: MongolText(
            widget.lyricEntry.text,
            style: style.copyWith(foreground: paintBlue),
          ),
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
