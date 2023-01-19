import 'dart:ui';

import 'package:custom_floating_action_button/custom_floating_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/pages/test.dart';
import 'package:gerkaraoke/pages/user.dart';
import 'package:heroicons/heroicons.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/user/queue.dart';
import 'package:gerkaraoke/views/home/home.dart';
import 'package:gerkaraoke/views/home/saved.dart';
import 'package:gerkaraoke/views/home/singers.dart';
import 'package:gerkaraoke/views/home/songs.dart';
import 'package:gerkaraoke/views/home/types.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {}

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) {
        final currentSongId = context.select((AppModel v) => v.currentSongId);
        if (currentSongId <= 0) return _renderScaffold(context);

        return _renderScaffold(context);

        return CustomFloatingActionButton(
          body: _renderScaffold(context),
          options: [
            FloatingActionButton.small(
              onPressed: () {
                final currentSongId = context.read<AppModel>().currentSongId;
                if (currentSongId <= 0) return;
                push(context, KaraokePage(currentSongId));
              },
              child: const Icon(Icons.play_arrow),
            ),
            FloatingActionButton.small(
              onPressed: () => push(context, const QueuePage()),
              child: const Icon(Icons.queue_music),
            ),
          ],
          backgroundColor: Colors.black12,
          type: CustomFloatingActionButtonType.verticalUp,
          openFloatingActionButton: const HeroIcon(HeroIcons.menu, color: Colors.black),
          closeFloatingActionButton: const HeroIcon(HeroIcons.x, color: Colors.black),
        );
      },
    );
  }

  Widget _renderBody(BuildContext context) {
    return IndexedStack(
      index: context.select((AppModel v) => v.tabIdx),
      children: const [
        HomeTabSectionView(),
        HomeTabSongsView(),
        HomeTabSingersView(),
        HomeTabSavedView(),
        HomeTabTypesView(),
      ],
    );
  }

  Widget _renderBottomBar(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      currentIndex: context.select((AppModel v) => v.tabIdx),
      items: const [
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.home, solid: false), label: 'a'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.musicNote, solid: false), label: 'c'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.user, solid: false), label: 'b'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.heart, solid: false), label: 'b'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.clipboardList, solid: false), label: 'b'),
      ],
      onTap: (e) => context.read<AppModel>().changeTab(e),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget? _renderFloatingActionButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => push(context, const QueuePage()),
      child: const Icon(Icons.music_note),
    );

    final currentSongId = context.select((AppModel v) => v.currentSongId);
    if (currentSongId > 0) {
      return FloatingActionButton(
        onPressed: () => push(context, KaraokePage(currentSongId)),
        child: const Icon(Icons.music_note),
      );
    }

    final isEmpty = context.select((AppModel v) => v.songs.isEmpty);
    if (isEmpty) return null;

    return FloatingActionButton(
      onPressed: () {
        //push(context, const QueuePage())

        final model = context.read<AppModel>();
        if (model.songs.isEmpty) return;

        final handler = service<AudioPlayerHandler>();
        if (!handler.player().playing) {
          push(context, const QueuePage());
          return;
        }

        if (handler.currentSongId <= 0) {
          push(context, const QueuePage());
          return;
        }

        push(context, KaraokePage(handler.currentSongId));
      },
      child: const Icon(Icons.music_note),
    );
  }

  Widget _renderScaffold(BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);

    return WillPopScope(
      onWillPop: () => _onWillPop(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ger Karaoke'),
          centerTitle: true,
          leading: _renderLeading(context),
          actions: [
            // IconButton(
            //   onPressed: () => push(context, const TestPage()),
            //   icon: const HeroIcon(
            //     HeroIcons.searchCircle,
            //     size: 24,
            //     solid: true,
            //   ),
            // ),
            if (MyApp.homeResponse?.login.enabled ?? false)
              IconButton(
                onPressed: () => push(context, const UserPage()),
                icon: const HeroIcon(
                  HeroIcons.userCircle,
                  size: 24,
                  solid: true,
                ),
              ),

            IconButton(
              onPressed: () => context.read<AppModel>().isLight = !context.read<AppModel>().isLight,
              icon: const HeroIcon(
                HeroIcons.reply,
                size: 24,
                solid: true,
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: Transform.scale(
                scale: 1.2,
                child: Image.asset('assets/img/home_background.png'),
              ),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22.0, sigmaY: 22.0),
                child: Container(
                  color: Colors.black.withOpacity(isLight ? 0.1 : 0.8),
                ),
              ),
            ),
            Positioned.fill(child: _renderBody(context)),
          ],
        ),
        bottomNavigationBar: _renderBottomBar(context),
        //floatingActionButton: currentSongId <= 0 ? _renderFloatingActionButton(context) : null,
      ),
    );
  }

  Future<bool> _onWillPop(BuildContext context) {
    final app = context.read<AppModel>();
    if (app.tabIdx == 0) {
      return Future.value(true);
    }

    app.changeTab(0);
    return Future.value(false);
  }

  Widget? _renderLeading(BuildContext context) {
    final currentSongId = context.select((AppModel v) => v.currentSongId);
    if (currentSongId > 0) {
      return IconButton(
        onPressed: () => push(context, KaraokePage(currentSongId)),
        icon: const Icon(Icons.music_note),
      );
    }

    final tab = context.select((AppModel v) => v.tabIdx);
    if (tab > 0) {
      return IconButton(
        onPressed: () => context.read<AppModel>().changeTab(0),
        icon: const Icon(Icons.arrow_back),
      );
    }

    return null;
    return IconButton(
      onPressed: () => push(context, const QueuePage()),
      icon: const Icon(Icons.queue_music),
    );
  }
}
