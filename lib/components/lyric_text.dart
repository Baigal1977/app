import 'package:flutter/material.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:gerkaraoke/helpers/ext.dart';

class TextClipper extends CustomClipper<Rect> {
  TextClipper({this.clipWidth = 1.0, this.clipHeight = 1.0});

  final double clipWidth, clipHeight;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * clipWidth, size.height * clipHeight);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) {
    return true;
  }
}

class LyricTextView extends StatefulWidget {
  const LyricTextView(
    this.lyricEntry, {
    required this.start,
    required this.position,
    Key? key,
  }) : super(key: key);

  final LyricEntry lyricEntry;
  final Duration position;
  final int start;

  @override
  _LyricTextViewState createState() => _LyricTextViewState();
}

class _LyricTextViewState extends State<LyricTextView> with AnimationMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    _animationController = createController();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);

    super.initState();
  }

  @override
  void didUpdateWidget(covariant LyricTextView oldWidget) {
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
    const style = TextStyle(fontSize: 32, color: Colors.white);

    return Stack(
      children: [
        Positioned(
          child: Text(widget.lyricEntry.text, style: style),
        ),
        Positioned(
          child: ClipRect(
            clipper: TextClipper(clipWidth: _animation.value),
            child: Text(
              widget.lyricEntry.text,
              style: style.copyWith(color: Colors.blue),
            ),
          ),
        ),
      ],
    );
  }
}
