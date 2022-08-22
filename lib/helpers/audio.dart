import 'package:audio_service/audio_service.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:just_audio/just_audio.dart';
import 'package:supercharged/supercharged.dart';

class AudioPlayerHandler extends BaseAudioHandler {
  final _player = AudioPlayer();
  int currentSongId = 0;

  AudioPlayerHandler() {}

  Future<Duration?> load(SongDetailResponseData data) {
    if (data.mp3Url == null) return Future.value(0.seconds);

    currentSongId = data.id;
    return _player.setUrl(data.mp3Url!).then((duration) {
      playbackState.add(playbackState.value.copyWith(
        processingState: AudioProcessingState.ready,
      ));

      playbackState.add(PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          MediaControl.pause,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          // MediaAction.seekForward,
          // MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 3],
        processingState: AudioProcessingState.ready,
        playing: true,
        updatePosition: 0.seconds,
        bufferedPosition: duration!,
        speed: 1.0,
        queueIndex: 0,
      ));

      mediaItem.add(MediaItem(
        id: data.id.toString(),
        album: data.singers.first.nameScript,
        title: data.name,
        artist: data.singers.first.nameScript,
        duration: duration,
        artUri: Uri.parse(data.singers.first.bigImgUrl),
      ));

      return duration;
    });
  }

  AudioPlayer player() => _player;

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> onNotificationDeleted() {
    info(player().playing);
    info('asd');

    if (player().playing) {
      return player().stop().then((value) => super.onNotificationDeleted());
    }

    return super.onNotificationDeleted();
  }

  @override
  Future<void> onTaskRemoved() {
    info('task removed');
    if (!player().playing) return super.onTaskRemoved();

    return player().stop().then((value) => super.onTaskRemoved());
  }
}
