import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:karaoke/views/home/home.dart';
import 'package:karaoke/views/home/saved.dart';
import 'package:karaoke/views/home/singers.dart';
import 'package:karaoke/views/home/categories.dart';
import 'package:karaoke/views/home/songs.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  int tabIdx = 0;

  void changeTab(int e) {
    tabIdx = e;
    notifyListeners();
  }
}

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              onPressed: () {},
              icon: const HeroIcon(HeroIcons.search),
            ),
          ],
        ),
        body: _renderBody(context),
        bottomNavigationBar: _renderBottomBar(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    return IndexedStack(
      index: context.select((_Model v) => v.tabIdx),
      children: const [
        HomeTabSectionView(),
        HomeTabCategoriesView(),
        HomeTabSingerView(),
        HomeTabSongsView(),
        HomeTabSavedView(),
      ],
    );
  }

  Widget _renderBottomBar(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      currentIndex: context.select((_Model v) => v.tabIdx),
      items: const [
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.home, solid: true), label: 'a'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.clipboardList, solid: true), label: 'b'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.user, solid: true), label: 'b'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.musicNote, solid: true), label: 'c'),
        BottomNavigationBarItem(icon: HeroIcon(HeroIcons.heart, solid: true), label: 'b'),
      ],
      onTap: (e) => context.read<_Model>().changeTab(e),
    );
  }
}
