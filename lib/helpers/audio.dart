import 'package:audio_service/audio_service.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:just_audio/just_audio.dart';
import 'package:supercharged/supercharged.dart';

class AudioPlayerHandler extends BaseAudioHandler {
  final _player = AudioPlayer();
  int currentSongId = 0;

  AudioPlayerHandler() {}

  /// Load a song. When [localPath] is given (an offline download) it plays the
  /// local file instead of streaming — so downloaded songs work with no network.
  Future<Duration?> load(SongDetailResponseData data, {String? localPath}) {
    if (localPath == null && data.mp3Url == null) return Future.value(0.seconds);

    currentSongId = data.id;
    final setFuture = localPath != null
        ? _player.setFilePath(localPath)
        : _player.setUrl(data.mp3Url!);
    return setFuture.then((duration) {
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

  /// Switch the playing track (karaoke ↔ vocal) while preserving the current
  /// position and play/pause state. Used by the player's mode toggle.
  Future<void> switchSource(String url) async {
    final pos = _player.position;
    final wasPlaying = _player.playing;
    await _player.setUrl(url);
    await _player.seek(pos);
    if (wasPlaying) _player.play();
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
