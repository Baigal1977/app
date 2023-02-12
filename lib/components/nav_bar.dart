import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/back_button.dart';
import 'package:gerkaraoke/helpers/ui.dart';

class BackNavBar extends StatelessWidget {
  const BackNavBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: MediaQuery.of(context).padding.top + pagePaddingVal,
          left: pagePaddingVal,
          child: const BackButtonArrow(isLight: false),
        ),
      ],
    );
  }
}
