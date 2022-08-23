import 'package:flutter/material.dart';

push(BuildContext context, Widget page) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => page),
  );
}

replace(BuildContext context, Widget page) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => page),
  );
}

pop(BuildContext context) {
  Navigator.pop(context);
}

popToRoot(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}
