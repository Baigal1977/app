import 'package:flutter/material.dart';
import 'package:karaoke/components/cards/image.dart';
import 'package:mongol/mongol.dart';

class HomeTabSectionView extends StatelessWidget {
  const HomeTabSectionView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _renderSection1(context),
          const SizedBox(height: 24),
          _renderSection2(context),
          const SizedBox(height: 24),
          _renderSection3(context),
        ],
      ),
    );
  }

  Widget _renderSection1(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MongolText(
            'ᠰᠢᠨ᠎ᠡ',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
          ),
          const SizedBox(width: 12),
          for (int i = 0; i < 10; i++) CardImageView(width: MediaQuery.of(context).size.width / 3),
        ],
      ),
    );
  }

  Widget _renderSection2(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MongolText(
            'ᠶᠡᠬᠡ ᠳᠠᠭᠤᠯᠠᠭᠰᠠᠨ',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
          ),
          const SizedBox(width: 12),
          for (int i = 0; i < 10; i++) CardImageView(width: MediaQuery.of(context).size.width / 4),
        ],
      ),
    );
  }

  Widget _renderSection3(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MongolText(
            'ᠬᠠᠮᠲᠤᠯᠢᠭ ᠳᠠᠭᠤᠴᠢᠳ',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
          ),
          for (int i = 0; i < 10; i++) CardImageView(width: MediaQuery.of(context).size.width / 8),
        ],
      ),
    );
  }
}
