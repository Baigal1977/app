import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/lyric_script_text.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:supercharged/supercharged.dart';

class LyricsScriptView extends StatefulWidget {
  const LyricsScriptView(
    this.lyrics,
    this.controller,
    this.currentPosition,
    this.totalDuration, {
    Key? key,
  }) : super(key: key);

  final Duration currentPosition;
  final Duration? totalDuration;
  final List<Lyric> lyrics;
  final ScrollController controller;

  @override
  State<LyricsScriptView> createState() => _LyricsScriptViewState();
}

class _LyricsScriptViewState extends State<LyricsScriptView> with AnimationMixin {
  int _currentIndex1 = 0;
  int _currentIndex2 = 1;

  @override
  void didUpdateWidget(covariant LyricsScriptView oldWidget) {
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

    if (i == _currentIndex2 && _currentIndex2 + 1 < lyrics.length) {
      setState(() => _currentIndex1 = _currentIndex2 + 1);
      return;
    }

    if (i == _currentIndex1 && _currentIndex1 + 1 < lyrics.length) {
      setState(() => _currentIndex2 = _currentIndex1 + 1);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lyrics.isEmpty) return Container();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _renderLine1(),
        w24(),
        _renderLine2(),
      ],
    );

    return Positioned.fill(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _renderLine1(),
          w24(),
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
      children.add(LyricScriptTextView(
        entry,
        position: widget.currentPosition,
        start: startTime,
        key: ValueKey<int>(startTime),
      ));
      startTime += entry.duration;
    }

    final diff = lyric.startTime - widget.currentPosition.inMilliseconds;
    final diffEnd = widget.currentPosition.inMilliseconds - lyric.endTime;
    var hide = false;
    if (widget.totalDuration != null && widget.totalDuration!.inSeconds <= widget.currentPosition.inSeconds) {
      hide = true;
    }

    return AnimatedOpacity(
      opacity: (diff > 8000 || diffEnd > 8000 || hide) ? 0.0 : 1.0,
      duration: 100.milliseconds,
      child: Container(
        child: Wrap(
          children: children,
          runSpacing: 12,
          spacing: 12,
          runAlignment: WrapAlignment.center,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          direction: Axis.vertical,
        ),
        height: MediaQuery.of(context).size.height,
        color: Colors.blue.withOpacity(.0),
        alignment: Alignment.center,
      ),
    );
  }
}
