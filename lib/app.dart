import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/models/app.dart';
import 'package:karaoke/pages/home.dart';
import 'package:karaoke/runner.dart';
import 'package:karaoke/services/api.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  static bool debug = false;
  static final appKey = GlobalKey();
  static final routeObserver = RouteObserver<PageRoute>();

  static Future init() async {
    await initProvider();
    await initServices();

    info('init');
  }

  static initProvider() async {
    final getIt = GetIt.instance;
    getIt.registerLazySingleton(() => AppModel());
  }

  static initServices() async {
    final getIt = GetIt.instance;
    getIt.registerLazySingleton(() => Logger());
    getIt.registerLazySingleton(() => ApiService());

    final audioHandler = await initKaraoke();
    getIt.registerSingleton(audioHandler);
  }

  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final getIt = GetIt.instance;

    return MultiProvider(
      key: appKey,
      providers: [
        ChangeNotifierProvider<AppModel>.value(value: getIt<AppModel>()),
      ],
      child: MaterialApp(
        title: 'Ger karaoke',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.deepPurple,
          primaryColorLight: Colors.indigo,
          primaryColorDark: Colors.black,
        ),
        home: const HomePage(),
        navigatorObservers: [
          FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
          RouteObserver<PageRoute>(),
        ],
      ),
    );
  }
}
