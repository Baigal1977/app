import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/actions.dart';
import 'package:gerkaraoke/components/back_button.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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
                //BackButtonArrow(isLight: !isLight),
                IconButton(
                  onPressed: () => pop(context),
                  icon: const Icon(Icons.arrow_back),
                  color: const Color(0xff5c6bef),
                ),
                const Spacer(),
                const RightActions(),
              ],
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    isLight ? "assets/img/logo_new.png" : "assets/img/logo_new_dark.png",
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
                      w24(),
                      const Expanded(flex: 2, child: Text('Утас:', textAlign: TextAlign.right)),
                      w12(),
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            InkWell(
                              child: _renderLink('80080808'),
                              onTap: () => launchUrl(Uri.parse('tel:80080808')),
                            ),
                            w12(),
                            InkWell(
                              child: _renderLink('80509050'),
                              onTap: () => launchUrl(Uri.parse('tel:80509050')),
                            ),
                          ],
                        ),
                      ),
                      w24(),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      w24(),
                      const Expanded(flex: 2, child: Text('Имейл:', textAlign: TextAlign.right)),
                      w12(),
                      Expanded(
                        flex: 3,
                        child: InkWell(
                          child: _renderLink('info@karaoke.mn'),
                          onTap: () => launchUrl(Uri.parse('email:info@karaoke.mn')),
                        ),
                      ),
                      w24(),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      w24(),
                      const Expanded(flex: 2, child: Text('Вэб хаяг:', textAlign: TextAlign.right)),
                      w12(),
                      Expanded(
                        flex: 3,
                        child: InkWell(
                          child: _renderLink('www.karaoke.mn'),
                          onTap: () => launchUrl(Uri.parse('https://www.karaoke.mn')),
                        ),
                      ),
                      w24(),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      w24(),
                      const Expanded(flex: 2, child: Text('Wechat:', textAlign: TextAlign.right)),
                      w12(),
                      const Expanded(flex: 3, child: Text('Sak karaoke studio')),
                      w24(),
                    ],
                  ),
                  h12(),
                  Row(
                    children: [
                      w24(),
                      const Expanded(flex: 2, child: Text('Манай хаяг:', textAlign: TextAlign.right)),
                      w12(),
                      const Expanded(flex: 3, child: Text('УБ хот Баянзүрх дүүрэг 14-р хороо Night plaza 6-6')),
                      w24(),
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

  Widget _renderLink(String s) {
    return Text(
      s,
      style: const TextStyle(
        color: Colors.blue,
        decoration: TextDecoration.underline,
        decorationStyle: TextDecorationStyle.solid,
      ),
    );
  }
}
