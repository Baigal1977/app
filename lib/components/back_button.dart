import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:heroicons/heroicons.dart';

class BackButtonArrow extends StatelessWidget {
  const BackButtonArrow({Key? key}) : super(key: key);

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
            const HeroIcon(
              HeroIcons.arrowLeft,
              size: 12,
            ),
            w6(),
            const Text(
              'Back',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
      onTap: () => pop(context),
    );
  }
}
