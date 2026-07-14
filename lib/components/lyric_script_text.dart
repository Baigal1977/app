import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/lyric_text.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:mongol/mongol.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:gerkaraoke/helpers/ext.dart';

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
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);

    super.initState();
  }

  @override
  void didUpdateWidget(covariant LyricScriptTextView oldWidget) {
    if (widget.position.inMilliseconds < widget.start || _animationController.status == AnimationStatus.completed) {
      super.didUpdateWidget(oldWidget);
      return;
    }

    // if (widget.position.inMilliseconds >= widget.lyricEntry.duration + widget.start) {
    //   _animationController.play(duration: 0.seconds);
    //
    //   super.didUpdateWidget(oldWidget);
    //   return;
    // }

    _animationController.play(
      duration: Duration(milliseconds: widget.lyricEntry.duration),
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

    const style = TextStyle(
      fontSize: 60,
      fontFamily: 'Baiti',
    );

    return Stack(
      children: [
        Positioned(
          child: MongolText(
            widget.lyricEntry.text,
            style: style.copyWith(foreground: paintBlack),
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
