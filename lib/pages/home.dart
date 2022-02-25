import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:karaoke/components/cards/image.dart';
import 'package:mongol/mongol.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(onPressed: () {}, icon: const HeroIcon(HeroIcons.search)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MongolText('Шинээр нэмэгдсэн'),
                  for (int i = 0; i < 10; i++)
                    CardImageView(
                      width: MediaQuery.of(context).size.width / 4,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MongolText('Хамгийн их дуулагдсан дуу'),
                  for (int i = 0; i < 10; i++)
                    CardImageView(
                      width: MediaQuery.of(context).size.width / 4,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MongolText('Хамтлаг дуучид'),
                  for (int i = 0; i < 10; i++)
                    CardImageView(
                      width: MediaQuery.of(context).size.width / 8,
                    ),
                ],
              ),
            )
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: HeroIcon(HeroIcons.home, solid: true), label: 'a'),
          BottomNavigationBarItem(icon: HeroIcon(HeroIcons.clipboardList, solid: true), label: 'b'),
          BottomNavigationBarItem(icon: HeroIcon(HeroIcons.user, solid: true), label: 'b'),
          BottomNavigationBarItem(icon: HeroIcon(HeroIcons.musicNote, solid: true), label: 'c'),
          BottomNavigationBarItem(icon: HeroIcon(HeroIcons.heart, solid: true), label: 'b'),
        ],
      ),
    );
  }
}
