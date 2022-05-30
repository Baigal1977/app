import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/lyric_text.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:simple_animations/simple_animations.dart';

class LyricsView extends StatefulWidget {
  const LyricsView(
    this.lyrics,
    this.controller,
    this.currentPosition, {
    Key? key,
  }) : super(key: key);

  final Duration currentPosition;
  final List<Lyric> lyrics;
  final ScrollController controller;

  @override
  _LyricsViewState createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> with AnimationMixin {
  int _currentIndex1 = 0;
  int _currentIndex2 = 1;

  @override
  void didUpdateWidget(covariant LyricsView oldWidget) {
    updateCountdown();
    super.didUpdateWidget(oldWidget);
  }

  void updateCountdown() {
    final currentPosition = widget.currentPosition;
    final lyrics = widget.lyrics;
    if (lyrics.isEmpty) return;

    if (currentPosition.inMilliseconds < lyrics.first.startTime) return;

    final currentMills = currentPosition.inMilliseconds;
    final i = lyrics.indexWhere((e) => currentMills >= e.startTime && currentMills <= e.endTime);
    if (i == 0) return;

    if (i == _currentIndex2) {
      setState(() => _currentIndex1 = _currentIndex2 + 1);
      return;
    }

    if (i == _currentIndex1) {
      setState(() => _currentIndex2 = _currentIndex1 + 1);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lyrics.isEmpty) return Container();

    return Positioned.fill(
      left: 32,
      right: 32,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 200),
          _renderLine1(),
          const SizedBox(height: 12),
          _renderLine2(),
        ],
      ),
    );
  }

  Widget _renderLine1() {
    return _renderLine(widget.lyrics[_currentIndex1]);
  }

  Widget _renderLine2() {
    return _renderLine(widget.lyrics[_currentIndex2]);
  }

  Widget _renderLine(Lyric lyric) {
    final children = <Widget>[];
    int startTime = lyric.startTime;
    for (final entry in lyric.entries) {
      children.add(LyricTextView(
        entry,
        position: widget.currentPosition,
        start: startTime,
        key: ValueKey<int>(startTime),
      ));
      startTime += entry.duration;
    }

    return Container(
      child: Wrap(
        children: children,
        runSpacing: 12,
        spacing: 12,
        runAlignment: WrapAlignment.center,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
      ),
      width: MediaQuery.of(context).size.width,
      color: Colors.blue.withOpacity(.0),
      alignment: Alignment.center,
    );
  }
}
