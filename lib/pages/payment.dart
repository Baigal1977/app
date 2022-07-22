import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:mongol/mongol.dart';

class PaymentPage extends StatelessWidget {
  const PaymentPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _renderBody(context),
    );
  }

  Widget _renderBody(BuildContext context) {
    info(MyApp.homeResponse!.payment.image);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(pagePaddingVal),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MongolText(
              'ᠬᠤᠭᠤᠴᠠᠭ᠎ᠠ\nᠳᠠᠭᠤᠰᠤᠭᠰᠠᠨ\nᠲᠤᠯᠠ\nᠳᠠᠬᠢᠨ\nᠰᠤᠩᠭᠠᠨ᠎ᠠ\nᠤᠤ',
              textAlign: MongolTextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontFamily: 'MongolianScript'),
            ),
            h24(),
            ClipRRect(
              borderRadius: BorderRadius.circular(pagePaddingVal),
              child: Image.network(MyApp.homeResponse!.payment.image),
            ),
          ],
        ),
      ),
    );
  }
}
