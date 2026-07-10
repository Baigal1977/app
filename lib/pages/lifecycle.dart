import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/components/queue_bar.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/onboarding.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LifecycleWatcher extends StatefulWidget {
  const LifecycleWatcher({Key? key}) : super(key: key);

  @override
  _LifecycleWatcherState createState() => _LifecycleWatcherState();
}

class _LifecycleWatcherState extends State<LifecycleWatcher> with WidgetsBindingObserver {
  AppLifecycleState? _lastLifecycleState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  ThemeData buildTheme(bool isLight) {
    return ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.deepPurple,
      primaryColorLight: Colors.indigo,
      primaryColorDark: Colors.black,
      scaffoldBackgroundColor: isLight ? Colors.white : Colors.black,
      //bgColor,
      appBarTheme: AppBarTheme(
        iconTheme: IconThemeData(
          color: isLight ? const Color(0xff5664e2) : Colors.white,
        ),
        //backgroundColor: toMaterialColor2(navColor),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isLight ? Colors.white : Colors.black,
        selectedItemColor: const Color(0xff5664e2),
        unselectedItemColor: isLight ? const Color(0xffd9d9d9) : Colors.grey.shade600,
      ),
      textTheme: TextTheme(
        bodySmall: TextStyle(
          color: isLight ? const Color(0xff272727) : Colors.white,
        ),
        bodyMedium: TextStyle(
          color: isLight ? const Color(0xff272727) : Colors.white,
        ),
        bodyLarge: TextStyle(
          color: isLight ? const Color(0xff272727) : Colors.white,
        ),
        titleSmall: TextStyle(
          color: isLight ? const Color(0xff272727) : Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLight = context.select((AppModel v) => v.isLight);

    return MaterialApp(
      navigatorKey: MyApp.navigatorKey,
      title: 'Ger karaoke',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(true),
      darkTheme: buildTheme(false),
      themeMode: ThemeMode.dark,
      home: const OnboardingGate(),
      navigatorObservers: [AppModel.routeObserver],
      builder: (context, child) {
        final isHome = context.select((AppModel v) => v.isHome);
        final showNowPlaying = context.select((AppModel v) => v.showNowPlaying);
        final currentSongId = context.select((AppModel v) => v.currentSongId);
        final horizontal =
            context.select((AppModel v) => v.directionHorizontal);

        // Home already shows its own QueueBar mini-player in the bottom nav —
        // don't stack a second (old-style) now-playing card over it.
        final showBar = currentSongId > 0 && showNowPlaying && !isHome;

        // IMPORTANT: the tree shape must be constant. `child` holds the app's
        // Navigator (GlobalKey) — conditionally wrapping it used to reparent
        // the whole element tree every time the player opened or closed,
        // which corrupted LayoutBuilder slots mid-layout ("'slot == null'"
        // assertion spam) and intermittently broke navigation. Only the
        // conditional SIBLINGS below vary; the Navigator's ancestor chain
        // (Stack > Column > Expanded) never changes.
        return Stack(
          children: [
            Column(
              children: [
                Expanded(child: child ?? const Loading()),
                if (showBar && horizontal) _renderNowPlaying(context, true),
              ],
            ),
            // Bichig mode: the horizontal Cyrillic card would break the
            // vertical-script layout — float the same vertical pill home uses.
            if (showBar && !horizontal)
              Positioned(
                right: 20,
                bottom: 26 + MediaQuery.of(context).padding.bottom,
                child: const QueueBarVertical(),
              ),
          ],
        );
      },
    );
  }

  Widget _renderNowPlaying(BuildContext context, bool includeBottomPadding) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Material(
        child: Consumer<AppModel>(
          builder: (context, model, _) {
            final song = context.select((AppModel v) => v.currentSong);
            if (song == null) return Container();
            if (MyApp.navigatorKey.currentContext == null) return Container();

            final currentPosition = context.select((AppModel v) => v.currentPosition);
            if (currentPosition == null) return Container();

            final totalDuration = context.select((AppModel v) => v.totalDuration);
            if (totalDuration == null) return Container();

            return GestureDetector(
              //onTap: () => push(MyApp.navigatorKey.currentContext!, SongPage(song.id)),
              onTap: () => push(MyApp.navigatorKey.currentContext!, KaraokePage(song.id)),
              behavior: HitTestBehavior.translucent,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xff9747ff), Color(0xff860f8e)],
                    stops: [0, 1],
                    begin: Alignment(-0.98, -0.19),
                    end: Alignment(0.98, 0.19),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              song.singers.first.smallImgUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        w16(),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                song.singers.map((e) => e.name).join(', '),
                                style: GoogleFonts.mulish(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              Text(song.nameNew, style: GoogleFonts.mulish())
                            ],
                          ),
                        ),
                      ],
                    ),
                    // h12(),
                    // SizedBox(
                    //   height: 3,
                    //   child: LayoutBuilder(
                    //     builder: (context, constraints) {
                    //       final right =
                    //           constraints.constrainWidth() * (currentPosition.inSeconds / totalDuration.inSeconds);
                    //
                    //       return Stack(
                    //         children: [
                    //           Positioned.fill(
                    //             child: Container(
                    //               height: 3,
                    //               decoration: BoxDecoration(
                    //                 color: const Color(0x5bd9d9d9),
                    //                 borderRadius: BorderRadius.circular(4),
                    //               ),
                    //             ),
                    //           ),
                    //           Positioned(
                    //             left: 0,
                    //             top: 0,
                    //             bottom: 0,
                    //             right: right,
                    //             child: Container(
                    //               height: 3,
                    //               decoration: BoxDecoration(
                    //                 color: const Color(0xfffaff0b),
                    //                 borderRadius: BorderRadius.circular(4),
                    //               ),
                    //             ),
                    //           ),
                    //         ],
                    //       );
                    //     },
                    //   ),
                    // ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
