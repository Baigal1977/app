import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';

class EmptyState extends StatelessWidget {
  const EmptyState(this.label, {Key? key}) : super(key: key);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/img/summer-party.png',
            width: MediaQuery.of(context).size.width / 2,
          ),
          h24(),
          Text(label),
        ],
      ),
    );
  }
}
