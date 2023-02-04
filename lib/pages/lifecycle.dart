import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/home.dart';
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
    final bgColor = toMaterialColor(MyApp.homeResponse?.colors.bg ?? '#333333');
    final navColor = toMaterialColor(MyApp.homeResponse?.colors.nav ?? '#333333');
    final isLight = context.select((AppModel v) => v.isLight);

    return MaterialApp(
      navigatorKey: MyApp.navigatorKey,
      title: 'Ger karaoke',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(true),
      darkTheme: buildTheme(false),
      themeMode: isLight ? ThemeMode.light : ThemeMode.dark,
      home: const HomePage(),
      navigatorObservers: [RouteObserver<PageRoute>()],
    );
  }
}
