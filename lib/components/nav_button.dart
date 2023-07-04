import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

class NewNavButton extends StatelessWidget {
  const NewNavButton({
    super.key,
    this.onTap,
    this.opacity = 0.5,
    required this.iconData,
  });

  final Function()? onTap;
  final double opacity;
  final HeroIcons iconData;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Material(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(opacity),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              HeroIcon(iconData, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
