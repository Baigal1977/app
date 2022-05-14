import 'package:flutter/material.dart';
import 'package:supercharged/supercharged.dart';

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

    if (widget.countdown >= 10) {
      setState(() => _show = true);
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
