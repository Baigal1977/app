import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/services/entities/home.dart';
import 'package:get_it/get_it.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/home.dart';
import 'package:gerkaraoke/runner.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  static bool debug = false;
  static final appKey = GlobalKey();
  static final routeObserver = RouteObserver<PageRoute>();
  static HomeResponse? homeResponse;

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

    // final audioHandler = await initKaraoke();
    // getIt.registerSingleton(audioHandler);

    try {
      final api = GetIt.instance<ApiService>();
      homeResponse = await api.home();
    } catch (e) {
      info(e);
    }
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
        navigatorObservers: [RouteObserver<PageRoute>()],
      ),
    );
  }
}
