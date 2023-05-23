import 'package:flutter/material.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';

class NewLyricsView2 extends StatefulWidget {
  const NewLyricsView2({
    Key? key,
    required List<Lyric> lyrics,
    required Duration currentPosition,
    required Duration totalDuration,
  }) : super(key: key);

  @override
  State<NewLyricsView2> createState() => _NewLyricsView2State();
}

class _NewLyricsView2State extends State<NewLyricsView2> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
