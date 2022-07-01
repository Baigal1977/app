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

popToRoot(BuildContext context) {
  Navigator.of(context).pushNamedAndRemoveUntil('/', ModalRoute.withName('/'));
}
