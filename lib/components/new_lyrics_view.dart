import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/new_lyrics_text_view.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:supercharged/supercharged.dart';

class NewLyricsView extends StatefulWidget {
  const NewLyricsView({
    Key? key,
    required this.lyrics,
    required this.currentPosition,
    required this.totalDuration,
    required this.playing,
    required this.direction,
  }) : super(key: key);

  final Duration currentPosition;
  final Duration? totalDuration;
  final List<Lyric> lyrics;
  final bool playing;
  final Axis direction;

  @override
  State<NewLyricsView> createState() => _NewLyricsViewState();
}

class _NewLyricsViewState extends State<NewLyricsView> {
  int currentPosition = 0;
  int? index1 = 0;
  int? index2 = 0;

  List<int> intermissions = [];

  bool odd = false;

  Random random = Random();

  @override
  void initState() {
    currentPosition = widget.currentPosition.inMilliseconds;

    for (int i = 0; i < widget.lyrics.length - 1; i++) {
      final diff = widget.lyrics[i + 1].startTime - widget.lyrics[i].endTime;
      if (diff > 8000) {
        info('intermission ${i + 1}');
        intermissions.add(i + 1);
      }
    }

    calculateIndex();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant NewLyricsView oldWidget) {
    currentPosition = widget.currentPosition.inMilliseconds;
    calculateIndex();
    super.didUpdateWidget(oldWidget);
  }

  void setIndex(int? idx1, int? idx2) {
    setState(() {
      index1 = idx1;
      index2 = idx2;
    });
  }

  void calculateIndex() {
    final currentIdx =
        widget.lyrics.indexWhere((lyric) => lyric.startTime >= currentPosition);

    if (currentIdx < 0) return;
    if (currentIdx == 0) return setIndex(0, 1);
    // if (currentIdx == widget.lyrics.length - 1) {
    //   if (currentIdx % 2 == 0) {
    //     setIndex(currentIdx - 1, currentIdx);
    //   } else {
    //     setIndex(currentIdx, null);
    //   }
    //
    //   return;
    // }

    print('=========');
    print(currentIdx);
    print(intermissions);

    if (intermissions.contains(currentIdx)) {
      odd = currentIdx % 2 == 1;

      print(currentPosition);
      print(widget.lyrics[currentIdx].startTime);

      final firstHide =
          (widget.lyrics[currentIdx - 1].endTime + 3.seconds.inMilliseconds) <
              currentPosition;

      final secondShow =
          (widget.lyrics[currentIdx].startTime - 8.seconds.inMilliseconds) <
              currentPosition;

      if (secondShow) {
        if ((currentIdx + 1) % 2 == 0) {
          return setIndex(currentIdx, currentIdx + 1);
        } else {
          return setIndex(currentIdx, currentIdx + 1);
        }
      }

      if (firstHide) return setIndex(null, null);
      if (currentIdx % 2 == 0) return setIndex(currentIdx - 2, currentIdx - 1);
      return setIndex(currentIdx - 1, currentIdx - 2);
    }

    if (!odd) {
      if (currentIdx % 2 == 0) {
        return setIndex(currentIdx, currentIdx - 1);
      } else {
        return setIndex(currentIdx - 1, currentIdx);
      }
    } else {
      if (currentIdx % 2 == 0) {
        return setIndex(currentIdx - 1, currentIdx);
      } else {
        return setIndex(currentIdx, currentIdx - 1);
      }
    }

    return;

    if (currentIdx < 0) {
      final idx = widget.lyrics.length - 1;
      if (idx % 2 == 0) {
        return setIndex(idx - 1, idx);
      } else {
        return setIndex(idx, idx - 1);
      }
    }

    if (intermissions.contains(currentIdx)) {
      if (currentPosition >= widget.lyrics[currentIdx - 1].endTime + 3000 &&
          currentPosition < widget.lyrics[currentIdx].startTime - 8000 &&
          index1 != null &&
          index2 != null) {
        setIndex(null, null);
        return;
      }

      if (currentPosition >= widget.lyrics[currentIdx].startTime - 8000 &&
          index1 == null &&
          index2 == null) {
        info('set $currentIdx ${currentIdx + 1}');
        setIndex(currentIdx, currentIdx + 1);
        return;
      }

      return;
    }

    if (currentIdx == widget.lyrics.length - 1) {
      if (currentIdx % 2 == 0) {
        return setIndex(currentIdx, currentIdx - 1);
      } else {
        return setIndex(currentIdx - 1, currentIdx);
      }
    }

    if (currentIdx % 2 == 0) {
      return setIndex(currentIdx, currentIdx - 1);
    } else {
      return setIndex(currentIdx - 1, currentIdx);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lyrics.isEmpty) return Container();

    return AnimatedOpacity(
      opacity: 1.0,
      duration: 100.milliseconds,
      child: Stack(
        children: [
          if (index1 != null)
            _renderLine(index1!, 1.0, widget.lyrics[index1!], true)
          else
            h24(),
          if (index2 != null)
            _renderLine(index2!, 1.0, widget.lyrics[index2!], false)
          else
            h24(),
        ],
      ),
    );

    return AnimatedOpacity(
      opacity: 1.0,
      duration: 100.milliseconds,
      child: Stack(
        children: [
          if (index1 != null)
            _renderLine(index1!, 1.0, widget.lyrics[index1!], true)
          else
            w24(),
          if (index2 != null)
            _renderLine(index2!, 1.0, widget.lyrics[index2!], false)
          else
            w24(),
        ],
      ),
    );
  }

  Widget _renderTextLine(Lyric lyric) {
    final children = <Widget>[];
    int startTime = lyric.startTime;
    int count = 1;
    for (final entry in lyric.entries) {
      children.add(NewLyricsTextView(
        lyricEntry: entry,
        position: currentPosition,
        start: startTime,
        key: ValueKey<int>(startTime + count),
        direction: widget.direction,
      ));
      startTime += entry.duration;
      count++;
    }

    return Container(
      color: Colors.blue.withOpacity(.0),
      alignment: Alignment.center,
      child: Wrap(
        runSpacing: 12,
        spacing: 12,
        runAlignment: WrapAlignment.center,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        direction: Axis.horizontal,
        children: children,
      ),
    );
  }

  Widget _renderLine(int idx, double opacity, Lyric currentLyric, bool insert) {
    final children = <Widget>[
      // w24(),
      // w24(),
      // w24(),
      // w24(),
    ];

    if (insert) {
      children.insert(0, _renderTextLine(currentLyric));
    } else {
      children.add(_renderTextLine(currentLyric));
    }

    return Align(
      alignment: Alignment.center,
      child: AnimatedOpacity(
        opacity: opacity,
        duration: 100.milliseconds,
        child: widget.direction == Axis.horizontal
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
              ),
      ),
    );
  }
}
