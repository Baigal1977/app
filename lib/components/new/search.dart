import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';

class NewSearchVertical extends StatelessWidget {
  const NewSearchVertical({
    super.key,
    this.hint,
    this.onChange,
  });

  final String? hint;
  final Function(String)? onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12).copyWith(top: 32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
        )
      ),
      child: MongolTextField(
        onChanged: onChange,
        // Center the text column (and its caret) in the field — the default
        // for a collapsed decoration is left-aligned, which parks the cursor
        // against the edge instead of over the hint column.
        textAlignHorizontal: TextAlignHorizontal.center,
        // Explicit style so the caret length/position matches the glyphs
        // instead of the theme's default font metrics.
        style: const TextStyle(
          color: Color(0xfff2f4f7),
          fontSize: 18,
          fontFamily: 'ClassicalMongolianDashitseden',
        ),
        cursorColor: const Color(0xff9543f6),
        // Without this the caret length falls back to the font's
        // preferredLineWidth, which for Dashitseden is ~3x the glyph column —
        // the caret then juts far out to the right of the text.
        cursorWidth: 20,
        decoration: InputDecoration.collapsed(
          hintText: hint ?? '',
          hintStyle: const TextStyle(
            color: Color(0xadf2f4f7),
            fontSize: 18,
            fontFamily: 'ClassicalMongolianDashitseden',
          ),
        ),
      ),
    );
  }
}
