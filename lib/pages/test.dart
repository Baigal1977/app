import 'package:flutter/material.dart';
import 'package:mongol/mongol.dart';

class TestPage extends StatelessWidget {
  const TestPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            SizedBox(
              height: 100,
              child: RotatedBox(
                quarterTurns: 1,
                child: TextField(
                  style: TextStyle(fontFamily: 'MongolianScript'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
