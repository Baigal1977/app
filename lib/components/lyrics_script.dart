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

  bool _hideLyrics = false;
  final _intermissions = <int>[];
  var _intermissionBreak = false;

  @override
  void didUpdateWidget(covariant LyricsScriptView oldWidget) {
    updateCountdown();

    super.didUpdateWidget(oldWidget);
  }

  @override
  void initState() {
    super.initState();

    _intermissions.clear();
    for (int i = 0; i < widget.lyrics.length - 1; i++) {
      final diff = widget.lyrics[i + 1].startTime - widget.lyrics[i].endTime;
      if (diff > 8000) {
        print('intermission $i $diff');
        _intermissions.add(i);
      }
    }
    setState(() => {});
  }

  void updateCountdown() {
    if (_intermissionBreak) return;

    final currentPosition = widget.currentPosition;
    final lyrics = widget.lyrics;
    if (lyrics.isEmpty) return;

    if (currentPosition.inMilliseconds < lyrics.first.startTime) return;

    final currentMills = currentPosition.inMilliseconds;
    final i = lyrics.indexWhere((e) => currentMills >= e.startTime && currentMills <= e.endTime);
    if (i == 0) return;
    if (_intermissions.contains(i) && !_intermissionBreak) {
      print('intermission $i');
      _intermissionBreak = true;
      setState(() => {});

      final diff = lyrics[i + 1].startTime - currentMills;
      Future.delayed(diff > 3100 ? 3.seconds : diff.milliseconds, () {
        setState(() => _hideLyrics = true);
        Future.delayed(100.milliseconds, () {
          _currentIndex1 = i + 1;
          _currentIndex2 = i + 2;
          setState(() => {});
        });
      });

      final nextStart = diff - 8000;
      print(diff);
      print(nextStart);
      Future.delayed(nextStart < 0 ? 0.milliseconds : nextStart.milliseconds, () {
        _hideLyrics = false;
        _intermissionBreak = false;
        setState(() => {});
      });

      return;
    }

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

    return AnimatedOpacity(
      opacity: _hideLyrics ? 0.0 : 1.0,
      duration: 100.milliseconds,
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

    return Container(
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
    );
  }
}
