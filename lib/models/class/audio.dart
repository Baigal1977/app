import 'package:audio_service/audio_service.dart';

class KaraokeAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  Future<void> play() async {}

  Future<void> pause() async {}

  Future<void> stop() async {}

  Future<void> seek(Duration position) async {}

  Future<void> skipToQueueItem(int i) async {}
}
