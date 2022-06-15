import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:just_audio/just_audio.dart';
import 'package:gerkaraoke/components/lyrics_script.dart';
import 'package:gerkaraoke/components/lyrics_timer.dart';
import 'package:gerkaraoke/components/slider_full.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/home/style.dart';
import 'package:gerkaraoke/services/entities/lyrics.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';
import 'package:http/http.dart' as http;
import 'package:wakelock/wakelock.dart';
import 'package:xml2json/xml2json.dart';

class _Model extends ChangeNotifier {
  final int id;
  late SongDetailResponse data;
  StyleListResponse? styles;
  StyleListResponseData? style;
  bool loading = true;

  final lyricsController = ScrollController();

  var isPlayPosted = false;

  String songName = '';
  String singer = '';
  String author = '';
  String styleCode = '';
  var lyrics = <Lyric>[];

  // player
  final player = AudioPlayer();
  int countdown = 0;
  Duration currentPosition = 0.seconds;
  PlayerState playerState = PlayerState(false, ProcessingState.idle);

  StreamSubscription<Duration>? _subscriptionPosition;
  StreamSubscription<PlayerState>? _subscriptionState;

  Duration? totalDuration;

  Duration get firstLyricStarts => Duration(milliseconds: lyrics.isEmpty ? 0 : lyrics.first.startTime);

  _Model(this.id) {
    final api = service<ApiService>();
    api.styles().then((styleResult) async {
      styles = styleResult;

      data = await api.songDetail(id);
      await loadLyrics();
      loadStyle();
      init();

      loading = false;
      notifyListeners();
    });
  }

  Future<void> loadLyrics() async {
    if (data.data.xmlUrl == null) return;

    return http.get(Uri.parse(data.data.xmlUrl!)).then((value) {
      try {
        final transformer = Xml2Json();
        transformer.parse(utf8.decode(value.bodyBytes));

        final jsonString = transformer.toBadgerfish();
        final data = jsonDecode(jsonString) as Map;

        songName = data['music']['details']['name']?['\$'] ?? '';
        singer = data['music']['details']['singer']?['\$'] ?? '';
        author = data['music']['details']['lyric']?['\$'] ?? '';
        styleCode = data['music']['details']['style']?['\$'] ?? '';

        final items = (data['music']['karaoke']['add'] as List);

        lyrics.clear();
        for (var e in items) {
          lyrics.add(Lyric.fromJson(e));
        }
        lyrics.sort((a, b) => a.startTime.compareTo(b.startTime));
      } catch (e) {
        print(e);
      }
    });
  }

  void loadStyle() {
    if (styleCode.isEmpty) return;
    if (styles == null) return;
    if (styles!.data.isEmpty) return;

    final filtered = styles!.data.filter((element) => element.code == styleCode);
    if (filtered.isEmpty) {
      style = styles!.data.first;
    } else {
      style = filtered.first;
    }
  }

  void updateCountdown() {
    if (lyrics.isEmpty) return;

    if (currentPosition.inMilliseconds < lyrics.first.startTime) {
      final dur = Duration(milliseconds: lyrics.first.startTime);
      countdown = (dur - currentPosition).inSeconds;
      return;
    }

    if (currentPosition.inMilliseconds > lyrics.last.startTime) {
      countdown = 0;
      return;
    }

    final currentMills = currentPosition.inMilliseconds;
    var i = lyrics.indexWhere((e) => currentMills < e.startTime);
    final dur = Duration(milliseconds: lyrics[i].startTime);
    countdown = (dur - currentPosition).inSeconds;
  }

  play() {
    player.play();
    // player.setSpeed(5);
    // player.setVolume(0.2);
  }

  pause() {
    player.pause();
  }

  prev() {
    // player.seek(const Duration(minutes: 2, seconds: 10));
    // player.setSpeed(1);
  }

  next() {
    // player.setSpeed(5);
  }

  void init() async {
    Wakelock.enable();

    totalDuration = await player.setUrl(data.data.mp3Url ?? '');
    notifyListeners();

    _subscriptionPosition = player.positionStream.listen((event) {
      currentPosition = event;
      updateCountdown();

      if (!isPlayPosted && event > const Duration(minutes: 1, seconds: 30)) {
        isPlayPosted = true;
        final api = service<ApiService>();
        api.playSong(id);
      }

      notifyListeners();
    });

    _subscriptionState = player.playerStateStream.listen((event) {
      playerState = event;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    Wakelock.disable();

    _subscriptionPosition?.cancel();
    _subscriptionState?.cancel();
    player.stop();
    player.dispose();

    super.dispose();
  }
}

class KaraokePage extends StatefulWidget {
  const KaraokePage(this.id, {Key? key}) : super(key: key);

  final int id;

  @override
  State<KaraokePage> createState() => _KaraokePageState();
}

class _KaraokePageState extends State<KaraokePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider(
        create: (_) => _Model(widget.id),
        builder: (context, _) => AnimatedSwitcher(
          duration: 300.milliseconds,
          child: _renderBody(context),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    return Stack(
      children: [
        _renderBackgroundSlide(context),
        _renderLyrics(context),
        _renderTimer(context),
        _renderProgressBar(context),
        _renderButtons(context),
        _renderInfo(context),
      ],
    );
  }

  Widget _renderBackgroundSlide(BuildContext context) {
    final style = context.select((_Model v) => v.style);
    if (style == null) return Positioned.fill(child: Container());

    return Positioned.fill(
      child: BackgroundImageSlider(images: style.data),
    );
  }

  Widget _renderLyrics(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return Container();

    final currentPosition = context.select((_Model v) => v.currentPosition);
    final started = context.select(
        (_Model v) => v.currentPosition.inMilliseconds > (v.firstLyricStarts.inMilliseconds - secondsForLyrics));
    final ended = context.select((_Model v) => v.currentPosition.inMilliseconds > v.lyrics.last.endTime + 3000);
    final totalDuration = context.select((_Model v) => v.totalDuration);

    return Positioned.fill(
      child: AnimatedSwitcher(
        duration: 300.milliseconds,
        child: !started || ended
            ? Container(key: ValueKey(started))
            : LyricsScriptView(
                _v(context).lyrics,
                _v(context).lyricsController,
                currentPosition,
                totalDuration,
                key: ValueKey(started),
              ),
      ),
    );
  }

  Widget _renderTimer(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return Container();

    final countdown = context.select((_Model v) => v.countdown);
    return LyricsTimerView(countdown);
  }

  Widget _renderButtons(BuildContext context) {
    final playing = context.select((_Model v) => v.playerState.playing);
    final inQueue = context.select((AppModel v) => v.songs.indexWhere((e) => e.id == widget.id) >= 0);
    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 32,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          inQueue ? _renderPrev(context) : Container(),
          w24(),
          playing ? _renderPause(context) : _renderPlay(context),
          w24(),
          inQueue ? _renderNext(context) : Container(),
        ],
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderPlay(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _v(context).play(),
      child: const Icon(Icons.play_arrow),
    );
  }

  Widget _renderPause(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _v(context).pause(),
      child: const Icon(Icons.pause),
    );
  }

  Widget _renderPrev(BuildContext context) {
    return FloatingActionButton.small(
      onPressed: () => _v(context).prev(),
      child: const Icon(Icons.skip_previous),
    );
  }

  Widget _renderNext(BuildContext context) {
    return FloatingActionButton.small(
      onPressed: () => _v(context).next(),
      child: const Icon(Icons.skip_next),
    );
  }

  Widget _renderProgressBar(BuildContext context) {
    final totalDuration = context.select((_Model v) => v.totalDuration);
    if (totalDuration == null) return Container();

    final duration = context.select((_Model v) => v.currentPosition);

    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 6,
      left: 0,
      right: 0,
      child: Opacity(
        opacity: 0.6,
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: (duration.inMinutes).toString().padLeft(2, '0')),
            const TextSpan(text: ':'),
            TextSpan(text: (duration.inSeconds % 60).toString().padLeft(2, '0')),
            const TextSpan(text: ' / '),
            TextSpan(text: (totalDuration.inMinutes).toString().padLeft(2, '0')),
            const TextSpan(text: ':'),
            TextSpan(text: (totalDuration.inSeconds % 60).toString().padLeft(2, '0')),
          ]),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _renderInfo(BuildContext context) {
    final data = context.select((_Model v) => v.data);
    final started = context
        .select((_Model v) => v.currentPosition.inMilliseconds > (v.firstLyricStarts.inMilliseconds - secondsForInfo));

    return Align(
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: 100.milliseconds,
        child: started
            ? Container(key: ValueKey(started))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MongolText(
                    data.data.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
                  ),
                  w12(),
                  Container(
                    width: MediaQuery.of(context).size.shortestSide / 2.5,
                    height: MediaQuery.of(context).size.shortestSide / 2.5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                      image: DecorationImage(
                        image: NetworkImage(data.data.singers.first.bigImgUrl),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(color: Colors.grey, width: 0.1),
                      boxShadow: [
                        BoxShadow(
                          offset: const Offset(0, 2),
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  w12(),
                  MongolText(
                    data.data.singers.map((e) => e.nameScript).join("\n"),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
                  ),
                ],
              ),
      ),
    );
    return Container();
    return AnimatedSwitcher(
      duration: 100.milliseconds,
      child: started
          ? Container(key: ValueKey(started))
          : Align(
              key: ValueKey(started),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MongolText(
                    data.data.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'MongolianScript'),
                  ),
                  w12(),
                  Container(
                    width: MediaQuery.of(context).size.shortestSide / 2.5,
                    height: MediaQuery.of(context).size.shortestSide / 2.5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                      image: DecorationImage(
                        image: NetworkImage(data.data.singers.first.bigImgUrl),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(color: Colors.grey, width: 0.1),
                      boxShadow: [
                        BoxShadow(
                          offset: const Offset(0, 2),
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  w12(),
                  MongolText(
                    data.data.singers.map((e) => e.nameScript).join("\n"),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
                  ),
                ],
              ),
            ),
    );
  }
}
