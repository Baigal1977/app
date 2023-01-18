import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';

class DividerView extends StatelessWidget {
  const DividerView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.2,
      child: _renderBody(context),
    );
  }

  Widget _renderBody(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: pagePaddingVal / 1,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xffd2d2d2),
            Colors.white,
            Color(0xffd2d2d2),
          ],
        ),
      ),
      height: 1,
    );
    return Padding(
      //padding: pagePadding(context),
      padding: const EdgeInsets.all(pagePaddingVal / 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _renderLine(context),
          w12(),
          Image.asset(
            'assets/img/logo.png',
            width: 24,
            height: 24,
            color: Colors.white,
          ),
          w12(),
          _renderLine(context),
        ],
      ),
    );
  }

  Widget _renderLine(BuildContext context) {
    return Expanded(
      child: Container(
        height: 0.5,
        color: Colors.white,
      ),
    );
  }
}
