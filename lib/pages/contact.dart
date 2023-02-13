import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/back_button.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:provider/provider.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);
    return Scaffold(
      body: BackgroundImage(
        child: Column(
          children: [
            SizedBox(height: pagePaddingVal + MediaQuery.of(context).padding.top),
            Row(
              children: [
                const SizedBox(width: pagePaddingVal),
                BackButtonArrow(isLight: !isLight),
              ],
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    "assets/img/logo_new.png",
                    width: MediaQuery.of(context).size.width / 2,
                  ),
                  // h24(),
                  // ElevatedButton(
                  //   onPressed: () {},
                  //   child: const Text('Санал хүсэлт илгээх'),
                  // ),
                  h24(),
                  Row(
                    children: [
                      const Expanded(flex: 2, child: Text('Утас:', textAlign: TextAlign.right)),
                      w12(),
                      const Expanded(flex: 3, child: Text('b')),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      const Expanded(flex: 2, child: Text('Имейл:', textAlign: TextAlign.right)),
                      w12(),
                      const Expanded(flex: 3, child: Text('b')),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      const Expanded(flex: 2, child: Text('Вэб хаяг:', textAlign: TextAlign.right)),
                      w12(),
                      const Expanded(flex: 3, child: Text('b')),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      const Expanded(flex: 2, child: Text('Wechat:', textAlign: TextAlign.right)),
                      w12(),
                      const Expanded(flex: 3, child: Text('b')),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      const Expanded(flex: 2, child: Text('Манай хаяг:', textAlign: TextAlign.right)),
                      w12(),
                      const Expanded(flex: 3, child: Text('b')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
