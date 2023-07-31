import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:get_it/get_it.dart';

Future<AudioPlayerHandler> initKaraoke() async {
  final handler = await AudioService.init(
    builder: () => AudioPlayerHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.dralien.karaoke.channel.audio',
      androidNotificationChannelName: 'Karaoke',
    ),
  );

  GetIt.instance.registerSingleton(handler);

  return handler;
}
