import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

import 'package:gerkaraoke/models/app.dart';

/// Cyrillic (Монгол) ↔ Mongol-bichig (ᠮᠣᠩᠭᠣᠯ) script toggle. Previously lived
/// top-right on the home screen; now shared so it can live in Profile and in
/// the first-launch onboarding.
class ScriptModeToggle extends StatelessWidget {
  const ScriptModeToggle({super.key});

  static const _activeColor = Color(0xff9543f6);
  static const _inactiveText = Color(0xccf2f2f2);

  @override
  Widget build(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    void select(Axis next) {
      final app = context.read<AppModel>();
      if (app.direction != next) app.direction = next;
    }

    return Container(
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment(
            active: horizontal,
            onTap: () => select(Axis.horizontal),
            child: Text(
              'Монгол',
              style: GoogleFonts.mulish(
                color: horizontal ? Colors.white : _inactiveText,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _segment(
            active: !horizontal,
            onTap: () => select(Axis.vertical),
            child: MongolText(
              'ᠮᠣᠩᠭᠣᠯ',
              style: const TextStyle(
                fontFamily: 'ClassicalMongolianDashitseden',
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ).copyWith(color: !horizontal ? Colors.white : _inactiveText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segment({
    required bool active,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? _activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(17),
        ),
        child: child,
      ),
    );
  }
}
