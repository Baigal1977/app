import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/home.dart';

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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _lastLifecycleState = state;
      info('asasd');
      info(state);
    });

    // if (state == AppLifecycleState.detached) {
    //   final handler = service<AudioPlayerHandler>();
    //   handler.pause();
    //   return;
    // }
    //
    // if (state == AppLifecycleState.resumed) {
    //   final handler = service<AudioPlayerHandler>();
    //   handler.play();
    //   return;
    // }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = toMaterialColor(MyApp.homeResponse?.colors.bg ?? '#333333');
    final navColor = toMaterialColor(MyApp.homeResponse?.colors.nav ?? '#333333');
    final themeData = ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.deepPurple,
      primaryColorLight: Colors.indigo,
      primaryColorDark: Colors.black,
      scaffoldBackgroundColor: bgColor,
      appBarTheme: AppBarTheme(
        backgroundColor: toMaterialColor2(navColor),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: toMaterialColor2(navColor),
      ),
    );

    return MaterialApp(
      navigatorKey: MyApp.navigatorKey,
      title: 'Ger karaoke',
      debugShowCheckedModeBanner: false,
      theme: themeData,
      home: const HomePage(),
      navigatorObservers: [RouteObserver<PageRoute>()],
    );
  }
}
