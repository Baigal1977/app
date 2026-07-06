import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/new/lyric_entry.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class NewLyrics extends StatefulWidget {
  const NewLyrics({
    required this.lyrics,
    required this.playing,
    required this.currentPosition,
    required this.totalDuration,
    required this.vertical,
    super.key,
  });

  final List<Lyric> lyrics;
  final bool playing;
  final Duration currentPosition;
  final Duration totalDuration;

  /// Render as vertical Mongol-bichig columns. Driven by the SONG (does it
  /// actually have Traditional lyrics), not the app-wide script mode —
  /// Cyrillic-fallback lyrics must never go through the vertical renderer.
  final bool vertical;

  @override
  State<NewLyrics> createState() => _NewLyricsState();
}

class _NewLyricsState extends State<NewLyrics> {
  int? idx1 = 0;
  int? idx2 = 1;
  int idx3 = 0;
  bool next = false;

  final gaps = <int>[];

  @override
  void initState() {
    for (int i = 0; i < widget.lyrics.length - 1; i++) {
      final diff = widget.lyrics[i + 1].startTime - widget.lyrics[i].endTime;
      if (diff > 8000) {
        gaps.add(i + 1);
      }
    }

    calculateIdx();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant NewLyrics oldWidget) {
    calculateIdx();
    super.didUpdateWidget(oldWidget);
  }

  void setIndex(int? a, int? b) {
    setState(() {
      idx1 = a;
      idx2 = b;
    });
  }

  void calculateIdx() {
    final p = widget.currentPosition.inMilliseconds;
    final idx3 = widget.lyrics.indexWhere((lyric) => lyric.startTime >= p);
    if (idx3 < 0) return;
    if (idx3 == 0) {
      next = false;
      return setIndex(0, 1);
    }

    // print(p);
    // print(widget.lyrics[idx3].startTime);
    // print(widget.lyrics[idx3 - 1].endTime);
    //
    // final e1 = widget.lyrics[idx3];
    // final e2 = widget.lyrics[idx3 - 1];
    // if (p < e1.startTime - 8000 && (e1.startTime - e2.endTime) > 3000) {
    //   next = idx3 % 2 == 1;
    //   return;
    // }
    //
    // if (p >= e1.startTime - 8000) {
    //   return setIndex(idx3, idx3 + 1);
    // }

    // print(idx3);
    // print(max);
    // print(widget.lyrics[max].entries.map((e) => e.text).join(' '));

    if (gaps.contains(idx3)) {
      next = idx3 % 2 == 1;

      final firstHide = (widget.lyrics[idx3 - 1].endTime + 3.seconds.inMilliseconds) < p;

      final secondShow = (widget.lyrics[idx3].startTime - 8.seconds.inMilliseconds) < p;

      if (secondShow) {
        if ((idx3 + 1) % 2 == 0) {
          return setIndex(idx3, idx3 + 1);
        } else {
          return setIndex(idx3, idx3 + 1);
        }
      }

      if (firstHide) return setIndex(null, null);
      if (idx3 % 2 == 0) return setIndex(idx3 - 2, idx3 - 1);
      return setIndex(idx3 - 1, idx3 - 2);
    }

    if (!next) {
      if (idx3 % 2 == 0) {
        return setIndex(idx3, idx3 - 1);
      } else {
        return setIndex(idx3 - 1, idx3);
      }
    } else {
      if (idx3 % 2 == 0) {
        return setIndex(idx3 - 1, idx3);
      } else {
        return setIndex(idx3, idx3 - 1);
      }
    }

    // return;
    //
    // final max = idx1 > idx2 ? idx1 : idx2;
    // if (max == widget.lyrics.length - 1) return;
    //
    // final p = widget.currentPosition.inMilliseconds;
    // for (int idx = 1; idx < widget.lyrics.length; idx++) {
    //   if (p >= widget.lyrics[idx - 1].endTime &&
    //       p <= widget.lyrics[idx].endTime) {
    //     idx3 = idx;
    //     break;
    //   }
    // }
    //
    // print(p);
    // print(widget.lyrics[max].startTime);
    // print(widget.lyrics[idx3 + 2].startTime);
    //
    // final d = widget.lyrics[max + 1].endTime - widget.lyrics[max].startTime;
    // print(d);
    // // if (d >= 5000 && max % 2 == 1 && !next) {
    // //   next = true;
    // // }
    // //
    // // if (d >= 5000 && max % 2 == 0 && next) {
    // //   next = false;
    // // }
    //
    // final l1 = widget.lyrics[idx1];
    // final l2 = widget.lyrics[idx2];
    // if (p >= l1.endTime) return setState(() => idx1 += 2);
    // if (p >= l2.endTime) return setState(() => idx2 += 2);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final horizontal = !widget.vertical;
      return Padding(
        padding: const EdgeInsets.all(24).copyWith(
          top: 24 + MediaQuery.of(context).padding.top,
          bottom: 24 + MediaQuery.of(context).padding.bottom,
        ),
        child: horizontal
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _renderLine(context, idx1, 0),
                  _renderLine(context, idx2, 1),
                ],
              )
            : Stack(
                children: [
                  _renderLine(context, idx1, 0),
                  _renderLine(context, idx2, 1),
                ],
              ),
      );
    });
  }

  Widget _renderLine(BuildContext context, int? idx, int pos) {
    if (idx == null) return Container();

    final e = widget.lyrics[idx];
    final horizontal = !widget.vertical;

    final children = <Widget>[];
    int start = e.startTime;
    for (var entry in e.entries) {
      children.add(NewLyricEntry(
        entry,
        start,
        widget.currentPosition,
        vertical: widget.vertical,
      ));
      start += entry.duration;
    }

    if (!horizontal) {
      return Align(
        key: ValueKey(idx),
        alignment: Alignment.center,
        child: Transform.translate(
          offset: Offset(pos % 2 == 0 ? -40 : 40, 0),
          child: AnimatedOpacity(
            opacity: calculateOpacity(idx),
            duration: 50.milliseconds,
            child: Wrap(
              direction: Axis.vertical,
              spacing: 24,
              children: children,
            ),
          ),
        ),
      );
    }

    return AnimatedOpacity(
      key: ValueKey(idx),
      opacity: calculateOpacity(idx),
      duration: 50.milliseconds,
      child: Wrap(
        alignment: WrapAlignment.center,
        direction: Axis.horizontal,
        spacing: 12,
        children: children,
      ),
    );

    return Align(
      key: ValueKey(idx),
      alignment: Alignment.center,
      child: Transform.translate(
        offset: Offset(0, pos % 2 == 0 ? -20 : 20),
        child: AnimatedOpacity(
          opacity: calculateOpacity(idx),
          duration: 50.milliseconds,
          child: Container(
            color: Colors.blue,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              // direction: Axis.horizontal,
              // spacing: 12,
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  double calculateOpacity(int idx) {
    return idx == idx1 || idx == idx2 ? 1.0 : 0.0;
  }
}
