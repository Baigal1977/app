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
