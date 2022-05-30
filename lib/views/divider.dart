import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';

class DividerView extends StatelessWidget {
  const DividerView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.1,
      child: _renderBody(context),
    );
  }

  Widget _renderBody(BuildContext context) {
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
