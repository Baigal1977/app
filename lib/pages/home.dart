import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/home_tab_user.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/contact.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/pages/song_list.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:heroicons/heroicons.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/user/queue.dart';
import 'package:gerkaraoke/views/home/home.dart';
import 'package:gerkaraoke/views/home/saved.dart';
import 'package:gerkaraoke/views/home/singers.dart';
import 'package:gerkaraoke/views/home/songs.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  @override
  void didChangeDependencies() {
    AppModel.routeObserver.subscribe(this, ModalRoute.of(context)!);
    super.didChangeDependencies();
  }

  @override
  void didPopNext() {
    context.read<AppModel>().isHome = true;
    super.didPopNext();
  }

  @override
  void didPushNext() {
    context.read<AppModel>().isHome = false;
    super.didPushNext();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        return _Model();
      },
      builder: (context, _) {
        final currentSongId = context.select((AppModel v) => v.currentSongId);
        if (currentSongId <= 0) return _renderScaffold(context);

        return _renderScaffold(context);
      },
    );
  }

  Widget _renderBody(BuildContext context) {
    var topSize = MediaQuery.of(context).padding.top;
    if (topSize == 0) topSize = pagePaddingVal;

    return IndexedStack(
      index: context.select((AppModel v) => v.tabIdx),
      children: const [
        HomeTabSectionView(),
        HomeTabSongsView(),
        HomeTabSingersView(),
        HomeTabSavedView(),
        HomeTabUserView(),
      ],
    );
  }

  Widget _renderBottomBar(BuildContext context) {
    final currentIndex = context.select((AppModel v) => v.tabIdx);
    return Container(
      height: 84 + MediaQuery.of(context).padding.bottom,
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _renderBottomBarItem(
            context,
            'assets/icons/majesticons_home.svg',
            currentIndex == AppModel.tabHome,
            () => context.read<AppModel>().changeTab(AppModel.tabHome),
          ),
          _renderBottomBarItem(
            context,
            'assets/icons/iconamoon_music-album-bold.svg',
            currentIndex == AppModel.tabSingers,
            () => context.read<AppModel>().changeTab(AppModel.tabSingers),
          ),
          _renderBottomBarItemBig(context),
          _renderBottomBarItem(
            context,
            'assets/icons/majesticons_heart.svg',
            currentIndex == AppModel.tabSaved,
            () => context.read<AppModel>().changeTab(AppModel.tabSaved),
          ),
          _renderBottomBarItem(
            context,
            'assets/icons/majesticons_user.svg',
            currentIndex == AppModel.tabTypes,
            () => context.read<AppModel>().changeTab(AppModel.tabTypes),
          ),
        ],
      ),
    );

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      currentIndex: context.select((AppModel v) => v.tabIdx),
      backgroundColor: Colors.black,
      items: const [
        BottomNavigationBarItem(
          icon: HeroIcon(HeroIcons.home, solid: false),
          label: 'a',
        ),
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
    final currentSongId = context.select((AppModel v) => v.currentSongId);
    final showNav = context.select((AppModel v) => v.tabIdx != AppModel.tabHome);
    final currentTab = context.select((AppModel v) => v.tabIdx);
    final actions = <Widget>[];

    if (currentTab == AppModel.tabSongs) {
      actions.add(renderPlaylistAction(context, onTap: () {
        final data = context
            .read<AppModel>()
            .songs
            .map((e) => HomeSong(
                  id: e.id,
                  name: e.name,
                  nameScript: e.nameNew,
                  singers: e.singers
                      .map((singer) => HomeSinger(
                            id: singer.id,
                            name: singer.name,
                            nameScript: singer.nameScript,
                            smallImageUrl: singer.smallImgUrl,
                            smallImageBlurHash: singer.smallImgBlurHash,
                            bigImageUrl: singer.bigImgUrl,
                            bigImageBlurHash: singer.bigImgBlurHash,
                            songsCount: singer.songsCount,
                          ))
                      .toList(),
                  viewCount: e.viewCount,
                  playCount: e.viewCount,
                ))
            .toList();

        push(context, SongListPage('Сонгосон', 'ᠰᠣᠩᠭᠣᠭᠰᠠᠨ', data));
      }));
    }

    return WillPopScope(
      onWillPop: () => _onWillPop(context),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: showNav
            ? PreferredSize(
                preferredSize: const Size.fromHeight(80),
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 26,
                    left: 26,
                    right: 26,
                  ),
                  child: Row(
                    children: [
                      renderLeading(context, onTap: () => context.read<AppModel>().changeTab(AppModel.tabHome)),
                      const Spacer(),
                      ...actions,
                    ],
                  ),
                ),
              )
            : null,
        // appBar: AppBar(
        //   backgroundColor: Colors.transparent,
        //   elevation: 0,
        //   centerTitle: true,
        //   leading: _renderLeading(context),
        //   actions: [
        //     //const SizedBox(width: 42),
        //     if (currentSongId > 0)
        //       IconButton(
        //         onPressed: () => push(context, KaraokePage(currentSongId)),
        //         icon: const Icon(Icons.music_note),
        //         color: const Color(0xff5c6bef),
        //       ),
        //     //const Spacer(),
        //     if (MyApp.homeResponse?.login.enabled ?? false)
        //       IconButton(
        //         onPressed: () => push(context, const UserPage()),
        //         icon: const HeroIcon(
        //           HeroIcons.userCircle,
        //           size: 24,
        //           solid: true,
        //           color: Color(0xff5c6bef),
        //         ),
        //       ),
        //     Switch(
        //       value: !isLight,
        //       onChanged: (e) => context.read<AppModel>().isLight =
        //           !context.read<AppModel>().isLight,
        //       inactiveThumbColor: const Color(0xff5c6bef),
        //       inactiveTrackColor: Colors.white,
        //       activeColor: const Color(0xff5c6bef),
        //       activeTrackColor: const Color(0xff707070),
        //     ),
        //     w12(),
        //   ],
        // ),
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

  Widget _renderLeading(BuildContext context) {
    final tab = context.select((AppModel v) => v.tabIdx);
    if (tab > 0) {
      return IconButton(
        onPressed: () => context.read<AppModel>().changeTab(0),
        icon: const Icon(Icons.arrow_back),
        color: const Color(0xff5c6bef),
      );
    }

    return IconButton(
      onPressed: () => push(context, const ContactPage()),
      icon: const Icon(Icons.menu),
      color: const Color(0xff5c6bef),
    );
  }

  Widget _renderBottomBarItem(
    BuildContext context,
    String iconPath,
    bool active,
    Function() onTap,
  ) {
    return GestureDetector(
      onTap: () {
        final currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus) currentFocus.unfocus();

        onTap();
      },
      behavior: HitTestBehavior.translucent,
      child: Container(
        color: Colors.transparent,
        child: SvgPicture.asset(
          iconPath,
          color: active ? const Color(0xffa63de5) : const Color(0xff403d57),
        ),
      ),
    );
  }

  Widget _renderBottomBarItemBig(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus) currentFocus.unfocus();

        context.read<AppModel>().changeTab(AppModel.tabSongs);
      },
      child: Container(
        height: 54,
        width: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(54),
          gradient: const LinearGradient(
            colors: [Color(0xff9540ef), Color(0xff871296)],
            stops: [0, 1],
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            HeroIcon(
              HeroIcons.musicNote,
              color: Colors.white,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
