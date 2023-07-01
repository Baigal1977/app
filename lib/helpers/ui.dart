import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/store.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/pages/user.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:heroicons/heroicons.dart';
import 'package:ms_material_color/ms_material_color.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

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

Widget h20() => const SizedBox(height: 20);

Widget h24() => const SizedBox(height: 24);

Widget h26() => const SizedBox(height: 26);

Widget h36() => const SizedBox(height: 36);

Widget h48() => const SizedBox(height: 48);

Widget w6() => const SizedBox(width: 6);

Widget w12() => const SizedBox(width: 12);

Widget w16() => const SizedBox(width: 16);

Widget w20() => const SizedBox(width: 20);

Widget w24() => const SizedBox(width: 24);

Widget w36() => const SizedBox(width: 36);

Widget renderSlogan() {
  return const Text(
    'Дуртай дуугаа сонсоод, дуул',
    style: TextStyle(
      color: Color(0xfff2f4f7),
      fontFamily: 'Mulish',
    ),
  );
}

Widget renderTitle(String label) {
  return Text(
    label,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 26,
      fontFamily: 'Mulish',
      fontWeight: FontWeight.w800,
    ),
  );
}

Widget renderSearch(
  BuildContext context,
  Function(String) onChanged, {
  String hint = 'Дууны нэрээр хайх',
}) {
  return TextField(
    autofocus: false,
    onChanged: (e) => onChanged(e),
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
      suffixIcon: const Icon(
        Icons.search,
        color: Colors.white,
        size: 24,
      ),
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xadf2f4f7),
        fontFamily: 'Mulish',
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.grey, width: 0.5),
        borderRadius: BorderRadius.circular(24),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.grey, width: 0.5),
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    style: const TextStyle(
      fontFamily: 'MongolianScript',
      color: Colors.white,
    ),
  );
}

Widget renderSong(BuildContext context, SongListResponseData item) {
  return GestureDetector(
    onTap: () {
      FocusManager.instance.primaryFocus?.unfocus();
      push(context, SongPage(item.id));
    },
    behavior: HitTestBehavior.translucent,
    child: Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0x26ffffff),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: CachedNetworkImage(
                imageUrl: item.singers.first.smallImageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          w12(),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.singers.map((e) => e.name).join(", "),
                  style: const TextStyle(
                    color: Color(0xfff2f4f7),
                    fontFamily: 'Mulish',
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Color(0xccf2f4f7),
                    fontSize: 12,
                    fontFamily: 'Mulish',
                  ),
                ),
              ],
            ),
          ),
          const HeroIcon(HeroIcons.play),
        ],
      ),
    ),
  );
}

Widget renderLeading(BuildContext context) {
  return SizedBox(
    width: 40,
    height: 40,
    child: Material(
      borderRadius: BorderRadius.circular(16),
      color: Colors.white.withOpacity(0.2),
      child: InkWell(
        onTap: () => pop(context),
        borderRadius: BorderRadius.circular(16),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            HeroIcon(HeroIcons.chevronLeft, size: 20),
          ],
        ),
      ),
    ),
  );
}

void checkVersion(BuildContext context) async {
  final packageInfo = await PackageInfo.fromPlatform();

  getVersion(packageInfo.packageName).then((version) {
    if (version == null) return;

    final storeVersion =
        version.version.split('.').map((e) => int.parse(e)).toList();
    final packageVersion =
        packageInfo.version.split('.').map((e) => int.parse(e)).toList();
    info(storeVersion);
    info(packageVersion);

    if (storeVersion.length != packageVersion.length) return;
    final num1 = storeVersion[0] + storeVersion[1] * 1000 + storeVersion[2];
    final num2 =
        packageVersion[0] + packageVersion[1] * 1000 + packageVersion[2];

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
              style: Theme.of(context)
                  .textTheme
                  .subtitle1
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            h24(),
            const Text('Шинэ хувилбар гарлаа, татаж авна уу?',
                maxLines: 4, textAlign: TextAlign.center),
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
            child: const Text('Шинэчлэх',
                style: TextStyle(fontWeight: FontWeight.bold)),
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

MsMaterialColor toMaterialColor(String hex) {
  final intColor = hexToInt(hex) + 4278190080;
  return MsMaterialColor(intColor);
}

MsMaterialColor toMaterialColor2(Color color) {
  return MsMaterialColor(color.value);
}

Color genColor(String hex, double shade) {
  final intColor = hexToInt(hex) + 4278190080;
  final color = Color(intColor);
  var hue = HSVColor.fromColor(color);
  if (shade > 1.0) {
    return hue.withValue(min(1, (shade - 2).abs())).toColor();
  } else {
    return hue.withSaturation(shade).withValue(1).toColor();
  }
}

Color toColor(String hex) => Color(hexToInt(hex));

List<Widget> navActions(BuildContext context) {
  return [];

  final isLight = context.select((AppModel v) => v.isLight);
  final currentSongId = context.select((AppModel v) => v.currentSongId);

  return [
    if (currentSongId > 0)
      IconButton(
        onPressed: () => push(context, KaraokePage(currentSongId)),
        icon: const Icon(Icons.music_note),
        color: const Color(0xff5c6bef),
      ),
    //const Spacer(),
    if (MyApp.homeResponse?.login.enabled ?? false)
      IconButton(
        onPressed: () => push(context, const UserPage()),
        icon: HeroIcon(
          HeroIcons.userCircle,
          size: 24,
          solid: true,
          color: isLight ? const Color(0xff5c6bef) : Colors.white,
        ),
      ),
    Switch(
      value: !isLight,
      onChanged: (e) =>
          context.read<AppModel>().isLight = !context.read<AppModel>().isLight,
      inactiveThumbColor: const Color(0xff5c6bef),
      inactiveTrackColor: Colors.white,
      activeColor: const Color(0xff5c6bef),
      activeTrackColor: const Color(0xff707070),
    ),
    w12(),
  ];
}
