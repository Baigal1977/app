import 'package:custom_floating_action_button/custom_floating_action_button.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/back_button.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/contact.dart';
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
                final currentSongId = context
                    .read<AppModel>()
                    .currentSongId;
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
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery
          .of(context)
          .padding
          .top * 2),
      child: IndexedStack(
        index: context.select((AppModel v) => v.tabIdx),
        children: const [
          HomeTabSectionView(),
          HomeTabSongsView(),
          HomeTabSingersView(),
          HomeTabSavedView(),
          HomeTabTypesView(),
        ],
      ),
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
      onTap: (e) {
        final currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }

        context.read<AppModel>().changeTab(e);
      },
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
        if (!handler
            .player()
            .playing) {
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
    final currentSongId = context.select((AppModel v) => v.currentSongId);

    return WillPopScope(
      onWillPop: () => _onWillPop(context),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: _renderLeading(context),
          actions: [
            //const SizedBox(width: 42),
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
                icon: const HeroIcon(
                  HeroIcons.userCircle,
                  size: 24,
                  solid: true,
                  color: Color(0xff5c6bef),
                ),
              ),
            Switch(
              value: !isLight,
              onChanged: (e) =>
              context
                  .read<AppModel>()
                  .isLight = !context
                  .read<AppModel>()
                  .isLight,
              inactiveThumbColor: const Color(0xff5c6bef),
              inactiveTrackColor: Colors.white,
              activeColor: const Color(0xff5c6bef),
              activeTrackColor: const Color(0xff707070),
            ),
            w12(),
          ],
        ),
        body: BackgroundImage(child: _renderBody(context)),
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

  Row _renderLeading(BuildContext context) {
    final tab = context.select((AppModel v) => v.tabIdx);

    return Row(
      children: [
        if (tab > 0)
          IconButton(
            onPressed: () => context.read<AppModel>().changeTab(0),
            icon: const Icon(Icons.arrow_back),
            color: const Color(0xff5c6bef),
          ),
        if (tab <= 0)
          IconButton(
            onPressed: () => push(context, const ContactPage()),
            icon: const Icon(Icons.menu),
            color: const Color(0xff5c6bef),
          ),
      ],
    );
  }
}
