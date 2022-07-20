import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:heroicons/heroicons.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/user/queue.dart';
import 'package:gerkaraoke/views/home/home.dart';
import 'package:gerkaraoke/views/home/saved.dart';
import 'package:gerkaraoke/views/home/singers.dart';
import 'package:gerkaraoke/views/home/songs.dart';
import 'package:gerkaraoke/views/home/types.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {}

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => Scaffold(
        //appBar: AppBar(),
        body: _renderBody(context),
        bottomNavigationBar: _renderBottomBar(context),
        floatingActionButton: _renderFloatingActionButton(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    return IndexedStack(
      index: context.select((AppModel v) => v.tabIdx),
      children: const [
        HomeTabSectionView(),
        HomeTabTypesView(),
        HomeTabSongsView(),
        HomeTabSingersView(),
        HomeTabSavedView(),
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
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.home, solid: true), label: 'a'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.clipboardList, solid: true), label: 'b'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.musicNote, solid: true), label: 'c'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.user, solid: true), label: 'b'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.heart, solid: true), label: 'b'),
      ],
      onTap: (e) => context.read<AppModel>().changeTab(e),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget? _renderFloatingActionButton(BuildContext context) {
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
}
