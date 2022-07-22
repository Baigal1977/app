import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/store.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const pagePaddingVal = 24.0;
const textScaleFactor = 1.6;

const secondsForInfo = 11000;
const secondsForLyrics = 8000;
const secondsForCountdown = 4000;

EdgeInsets pagePadding(BuildContext context) {
  return const EdgeInsets.all(pagePaddingVal).copyWith(
    bottom: pagePaddingVal + MediaQuery.of(context).padding.bottom,
  );
}

Widget h6() => const SizedBox(height: 6);

Widget h12() => const SizedBox(height: 12);

Widget h24() => const SizedBox(height: 24);

Widget h36() => const SizedBox(height: 36);

Widget h48() => const SizedBox(height: 48);

Widget w6() => const SizedBox(width: 6);

Widget w12() => const SizedBox(width: 12);

Widget w16() => const SizedBox(width: 16);

Widget w24() => const SizedBox(width: 24);

void checkVersion(BuildContext context) async {
  final packageInfo = await PackageInfo.fromPlatform();

  getVersion(packageInfo.packageName).then((version) {
    if (version == null) return;

    final storeVersion = version.version.split('.').map((e) => int.parse(e)).toList();
    final packageVersion = packageInfo.version.split('.').map((e) => int.parse(e)).toList();
    info(storeVersion);
    info(packageVersion);

    if (storeVersion.length != packageVersion.length) return;
    final num1 = storeVersion[0] + storeVersion[1] * 1000 + storeVersion[2];
    final num2 = packageVersion[0] + packageVersion[1] * 1000 + packageVersion[2];

    if (num1 <= num2) return;
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xfffbfbfb),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Шинэ хувилбар татах',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.subtitle1?.copyWith(fontWeight: FontWeight.w600),
            ),
            h24(),
            const Text('Шинэ хувилбар гарлаа, татаж авна уу?', maxLines: 4, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Алгасах'),
          ),
          TextButton(
            onPressed: () async {
              final url = version.url;
              if (await canLaunch(url)) launch(url);
            },
            child: const Text('Шинэчлэх', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  });
}

int hexToInt(String hex) {
  hex = hex.replaceAll('#', '');

  int val = 0;
  int len = hex.length;
  for (int i = 0; i < len; i++) {
    int hexDigit = hex.codeUnitAt(i);
    if (hexDigit >= 48 && hexDigit <= 57) {
      val += (hexDigit - 48) * (1 << (4 * (len - 1 - i)));
    } else if (hexDigit >= 65 && hexDigit <= 70) {
      // A..F
      val += (hexDigit - 55) * (1 << (4 * (len - 1 - i)));
    } else if (hexDigit >= 97 && hexDigit <= 102) {
      // a..f
      val += (hexDigit - 87) * (1 << (4 * (len - 1 - i)));
    } else {
      throw const FormatException("Invalid hexadecimal value");
    }
  }
  return val;
}

toMaterialColor(String hex) {
  final intColor = hexToInt(hex);
  final mainColor = Color(intColor);
  final color = {
    50: mainColor.withOpacity(0.1),
    100: mainColor.withOpacity(.2),
    200: mainColor.withOpacity(.3),
    300: mainColor.withOpacity(.4),
    400: mainColor.withOpacity(.5),
    500: mainColor.withOpacity(.6),
    600: mainColor.withOpacity(.7),
    700: mainColor.withOpacity(.8),
    800: mainColor.withOpacity(.9),
    900: mainColor.withOpacity(1),
  };
  return MaterialColor(intColor, color);
}

toColor(String hex) => Color(hexToInt(hex));
