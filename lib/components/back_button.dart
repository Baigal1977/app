import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:heroicons/heroicons.dart';

class BackButtonArrow extends StatelessWidget {
  const BackButtonArrow({Key? key, this.isLight = true}) : super(key: key);

  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            HeroIcon(
              HeroIcons.arrowLeft,
              size: 12,
              color: isLight ? Colors.white : Colors.black,
            ),
            w6(),
            Text(
              'Back',
              style: TextStyle(color: isLight ? Colors.white : Colors.black),
            ),
          ],
        ),
      ),
      onTap: () => pop(context),
    );
  }
}
