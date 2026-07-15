import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ext.dart';

class LyricsTimerView extends StatefulWidget {
  const LyricsTimerView(this.countdown, {Key? key}) : super(key: key);

  final int countdown;

  @override
  State<LyricsTimerView> createState() => _LyricsTimerViewState();
}

class _LyricsTimerViewState extends State<LyricsTimerView> {
  bool _show = false;

  @override
  void didUpdateWidget(covariant LyricsTimerView oldWidget) {
    update();
    super.didUpdateWidget(oldWidget);
  }

  void update() {
    if (_show && widget.countdown == 0) {
      setState(() => _show = false);
      return;
    }

    // Arm as soon as a genuine countdown appears. The display window is 3-2-1
    // (countdown < 4), so arming at >= 4 catches it just before it becomes
    // visible. Songs whose first lyric / instrumental gap is only 4-9s in
    // (e.g. Баяндалай "Дурлал гэдэг", first line at ~7.8s) used to never arm
    // with the old >= 10 threshold, so their 3-2-1 never showed.
    if (widget.countdown >= 4) {
      if (!_show) setState(() => _show = true);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return Container();
    if (widget.countdown >= 4) return Container();

    final _w = MediaQuery.of(context).size.shortestSide / 4;
    return Positioned.fill(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(_w),
            child: Container(
              width: _w,
              height: _w,
              color: Colors.black.withOpacity(0.4),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: 00.milliseconds,
                switchInCurve: Curves.easeInOutCirc,
                child: Text(
                  '${widget.countdown}',
                  key: ValueKey<int>(widget.countdown),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 58,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
