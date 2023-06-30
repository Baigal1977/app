import 'package:flutter/cupertino.dart';

class ViewPage extends StatelessWidget {
  const ViewPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/img/background.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: child,
    );
  }
}
