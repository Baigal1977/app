import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/pages/user.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

class RightActions extends StatelessWidget {
  const RightActions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);
    final currentSongId = context.select((AppModel v) => v.currentSongId);

    return Row(
      children: [
        if (currentSongId > 0)
          IconButton(
            onPressed: () => push(context, KaraokePage(currentSongId)),
            icon: const Icon(Icons.music_note),
            color: const Color(0xff5c6bef),
          ),
        if (MyApp.homeResponse?.login.enabled ?? false)
          IconButton(
            onPressed: () => push(context, const UserPage()),
            icon: const HeroIcon(
              HeroIcons.userCircle,
              size: 24,
              style: HeroIconStyle.solid,
              color: Color(0xff5c6bef),
            ),
          ),
        Switch(
          value: !isLight,
          onChanged: (e) => context.read<AppModel>().isLight = !context.read<AppModel>().isLight,
          inactiveThumbColor: const Color(0xff5c6bef),
          inactiveTrackColor: Colors.white,
          activeColor: const Color(0xff5c6bef),
          activeTrackColor: const Color(0xff707070),
        ),
      ],
    );
  }
}
