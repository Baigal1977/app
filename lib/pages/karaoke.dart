import 'dart:async';
import 'dart:convert';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/lyrics.dart';
import 'package:gerkaraoke/components/new/song_header_vertical.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/payment.dart';
import 'package:gerkaraoke/pages/user.dart';
import 'package:gerkaraoke/pages/user/queue.dart';
import 'package:get_it/get_it.dart';
import 'package:heroicons/heroicons.dart';
import 'package:just_audio/just_audio.dart';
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
import 'package:sprintf/sprintf.dart';
import 'package:supercharged/supercharged.dart';
import 'package:http/http.dart' as http;
import 'package:wakelock/wakelock.dart';
import 'package:xml2json/xml2json.dart';

class _Model extends ChangeNotifier {
  bool _mounted = false;

  final int id;
  final bool autoStart;
  final BuildContext context;

  late SongDetailResponse data;
  StyleListResponse? styles;
  StyleListResponseData? style;
  bool loading = true;

  final lyricsController = ScrollController();

  var isPlayPosted = false;
  var isPlayLoading = false;

  String songName = '';
  String singer = '';
  String author = '';
  String composer = '';
  String styleCode = '';
  var lyrics = <Lyric>[];
  var lyricsNew = <Lyric>[];

  // player
  final player = AudioPlayer();
  late AudioPlayerHandler handler;

  int countdown = 0;
  Duration currentPosition = 0.seconds;
  PlayerState playerState = PlayerState(false, ProcessingState.idle);

  StreamSubscription<Duration>? _subscriptionPosition;
  StreamSubscription<PlayerState>? _subscriptionState;

  Duration? totalDuration;

  bool checkingPayment = false;

  Duration get firstLyricStarts => Duration(milliseconds: lyrics.isEmpty ? 0 : lyrics.first.startTime);

  _Model(this.context, this.id, this.autoStart) {
    _mounted = true;

    handler = service<AudioPlayerHandler>();

    final api = service<ApiService>();
    api.me().then((value) {
      final appModel = context.read<AppModel>();
      appModel.me = value;

      ApiService.token.then((tokenValue) {
        appModel.token = tokenValue;
      });
    });

    api.styles().then((styleResult) async {
      styles = styleResult;

      data = await api.songDetail(id);
      await loadLyrics();
      loadStyle();

      if (handler.currentSongId == id) subscribe();

      loading = false;
      notifyListeners();

      //if (autoStart) await start();

      if (handler.currentSongId != id) await start();
    });
  }

  Future<void> loadLyrics() async {
    if (data.data.xmlUrl != null) {
      lyrics = await loadLyricsNew(data.data.xmlUrl!);
    }

    if (data.data.xmlUrlNew != null) {
      lyricsNew = await loadLyricsNew(data.data.xmlUrlNew!);
    }
  }

  Future<List<Lyric>> loadLyricsNew(String xml) async {
    return await http.get(Uri.parse(xml)).then((value) {
      try {
        final transformer = Xml2Json();
        transformer.parse(utf8.decode(value.bodyBytes));

        final jsonString = transformer.toBadgerfish();
        final xmlData = jsonDecode(jsonString) as Map;

        songName = xmlData['music']['details']['name']?['\$'] ?? '';
        singer = xmlData['music']['details']['singer']?['\$'] ?? '';
        author = xmlData['music']['details']['lyric']?['\$'] ?? '';
        composer = xmlData['music']['details']['composer']?['\$'] ?? '';
        //styleCode = xmlData['music']['details']['style']?['\$'] ?? '';
        styleCode = data.data.style;

        final items = (xmlData['music']['karaoke']['add'] as List);

        final lyrics = <Lyric>[];

        lyrics.clear();
        for (var e in items) {
          lyrics.add(Lyric.fromJson(e));
        }
        lyrics.sort((a, b) => a.startTime.compareTo(b.startTime));

        // final intermissions = <int>[];
        // for (var i = 0; i < lyrics.length; i++) {
        //   if (i == 0) continue;
        //
        //   final dif = lyrics[i].startTime - lyrics[i - 1].endTime;
        //   if (dif <= 8000) continue;
        //
        //   intermissions.add(i);
        // }

        // print('inter');
        // print(intermissions);
        // for (var idx in intermissions) {
        //   if (idx % 2 == 0) continue;
        //   final startTime = lyrics[idx - 1].endTime;
        //   lyrics.insert(idx - 1, Lyric(startTime, startTime + 1, []));
        // }

        if (lyrics.length % 2 != 0) {
          final startTime = lyrics[lyrics.length - 1].endTime;
          lyrics.add(Lyric(startTime, startTime + 1, []));
        }

        return lyrics;
      } catch (e) {
        print(e);
        print(StackTrace.current);
      }

      return [];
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
    for (var i = 0; i < lyrics.length; i++) {
      if (i == 0) continue;

      final m = currentMills;
      final between = m >= lyrics[i - 1].endTime && m <= lyrics[i].startTime;
      if (!between) continue;

      final dif = lyrics[i].startTime - lyrics[i - 1].endTime;
      if (dif <= 8000) continue;

      final dur = Duration(milliseconds: lyrics[i].startTime);
      countdown = (dur - currentPosition).inSeconds;

      break;
    }
  }

  play() async {
    // loadLyrics();
    // handler.player().setVolume(1);
    handler.player().setSpeed(1);
    // handler.player().seek(180.seconds);
    handler.play();
  }

  start() async {
    context.read<AppModel>().currentSongId = data.data.id;
    context.read<AppModel>().currentSong = data.data;

    isPlayLoading = true;
    notifyListeners();

    totalDuration = await handler.load(data.data);
    Future.delayed(10.milliseconds, () => context.read<AppModel>().totalDuration = totalDuration);

    subscribe();

    handler.play();

    isPlayLoading = false;
    notifyListeners();
  }

  Future<void> pause() {
    return handler.pause();
  }

  Future<void> stop() {
    handler.currentSongId = 0;
    context.read<AppModel>().currentSongId = 0;
    return handler.player().stop();
  }

  void subscribe() {
    Wakelock.enable();

    _subscriptionPosition?.cancel();
    _subscriptionState?.cancel();

    info('subscribed');

    _subscriptionPosition = handler.player().positionStream.listen((event) {
      if (!_mounted) return;

      GetIt.instance<AppModel>().currentPosition = currentPosition;

      currentPosition = event;
      totalDuration = handler.player().duration;

      updateCountdown();

      final isPaymentEnabled = MyApp.homeResponse?.payment.enabled ?? false;
      final isLoginEnabled = MyApp.homeResponse?.login.enabled ?? false;
      if (isPaymentEnabled && isLoginEnabled && event > 30.seconds && !checkingPayment) {
        //checkPayment();
      }

      // if (!isPlayPosted && event > const Duration(minutes: 1, seconds: 30)) {
      //   isPlayPosted = true;
      //   final api = service<ApiService>();
      //   api.playSong(id);
      // }

      if (!isPlayPosted && event > 40.seconds) {
        isPlayPosted = true;
        final api = service<ApiService>();
        api.playSong(id);
      }

      notifyListeners();
    });

    _subscriptionState = handler.player().playerStateStream.listen((event) {
      if (!_mounted) return;

      playerState = event;

      handler.playbackState.add(PlaybackState(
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
        playing: event.playing,
        updatePosition: currentPosition,
        bufferedPosition: totalDuration ?? 0.seconds,
        speed: 1.0,
        queueIndex: 0,
      ));

      handler.mediaItem.add(MediaItem(
        id: data.data.id.toString(),
        album: data.data.singers.first.nameScript,
        title: data.data.name,
        artist: data.data.singers.first.nameScript,
        duration: totalDuration ?? 0.seconds,
        artUri: Uri.parse(data.data.singers.first.bigImgUrl),
      ));

      info('$currentPosition $totalDuration $event');

      if (event.processingState == ProcessingState.completed) {
        currentPosition = 0.seconds;
        handler.player().stop();
        handler.currentSongId = 0;

        context.read<AppModel>().currentSongId = 0;

        next(remove: true);
      }

      notifyListeners();
    });

    notifyListeners();
  }

  @override
  void dispose() {
    _mounted = false;

    Wakelock.disable();

    _subscriptionPosition?.cancel();
    _subscriptionState?.cancel();

    super.dispose();
  }

  void next({bool remove = false}) {
    final appModel = context.read<AppModel>();
    if (appModel.songs.isEmpty) {
      stop();
      popToRoot(context);
      return;
    }

    if (appModel.songs.length == 1 && appModel.songs[0].id == id) {
      appModel.remove(appModel.songs[0]);
      stop();
      popToRoot(context);
      return;
    }

    final queueIdx = appModel.songs.indexWhere((e) => e.id == id);
    if (queueIdx < 0) {
      replace(context, KaraokePage(appModel.songs.first.id, autoPlay: true));
      return;
    }

    final currentSong = appModel.songs[queueIdx];
    final nextSong = appModel.songs[(queueIdx + 1) % appModel.songs.length];
    appModel.remove(currentSong);
    replace(context, KaraokePage(nextSong.id, autoPlay: true));
  }

  Future<void> gotoPayment() {
    return pause().whenComplete(() {
      checkingPayment = false;
      push(context, const PaymentPage());
    });
  }

  Future<void> checkPayment() {
    checkingPayment = true;

    final voidFuture = Future.value();
    final isPaymentEnabled = MyApp.homeResponse?.payment.enabled ?? false;
    final isLoginEnabled = MyApp.homeResponse?.login.enabled ?? false;
    if (!isPaymentEnabled) return voidFuture;
    if (!isLoginEnabled) return voidFuture;

    final user = context.read<AppModel>().me;

    info('user');
    info(user);

    if (user == null) {
      return pause().whenComplete(() {
        checkingPayment = false;
        push(context, const UserPage());
      });
    }

    if (user['valid_until'] == null) {
      return gotoPayment();
    }

    final validUntil = DateTime.parse(user['valid_until']);
    if (validUntil.isAfter(DateTime.now())) return voidFuture;

    return gotoPayment();
  }

  void replay() async {
    handler.player().seek(0.minutes);
    handler.player().setVolume(1);
    handler.player().setSpeed(1);
    //handler.player().seek(150.seconds);
    handler.player().play();
  }

  void updateCurrentPosition(Duration e) {
    currentPosition = e;
    notifyListeners();
  }
}

class KaraokePage extends StatefulWidget {
  const KaraokePage(
    this.id, {
    Key? key,
    this.autoPlay = false,
  }) : super(key: key);

  final int id;
  final bool autoPlay;

  @override
  State<KaraokePage> createState() => _KaraokePageState();
}

class _KaraokePageState extends State<KaraokePage> with RouteAware {
  @override
  void didChangeDependencies() {
    AppModel.routeObserver.subscribe(this, ModalRoute.of(context)!);
    super.didChangeDependencies();
  }

  @override
  void didPush() {
    super.didPushNext();
    Future.delayed(20.milliseconds, () => GetIt.instance<AppModel>().showNowPlaying = false);
  }

  @override
  void didPop() {
    super.didPop();
    Future.delayed(20.milliseconds, () => GetIt.instance<AppModel>().showNowPlaying = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider(
        create: (context) => _Model(context, widget.id, widget.autoPlay),
        builder: (context, _) => AnimatedSwitcher(
          duration: 300.milliseconds,
          child: BackgroundImage(
            child: _renderBody(context),
          ),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    final data = context.select((_Model v) => v.data);
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    final started = context.select((_Model v) => v.countdown <= 3);
    final author = context.select((_Model v) => v.author);
    final composer = context.select((_Model v) => v.composer);

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: !started
                    ? NewSongHeaderVertical(
                        [data.data.singers.first.bigImgUrl],
                        data.data.singers.map((e) => horizontal ? e.name : e.nameScript).join(", "),
                        horizontal ? data.data.nameNew : data.data.name,
                        data.data.viewCount,
                        showLeading: false,
                        author: author,
                        composer: composer,
                      )
                    : _renderLyrics(context),
              ),
              _renderTimer(context),
              Positioned(
                left: 26,
                top: 26 + MediaQuery.of(context).padding.top,
                child: renderLeading(context),
              ),
            ],
          ),
        ),
        h20(),
        _renderPlayerInfo(context),
        h20(),
        SizedBox(height: MediaQuery.of(context).padding.bottom),
      ],
    );

    return const Stack(
      children: [
        // _renderBackgroundSlide(context),
        // _renderLyrics(context),
        // _renderTimer(context),
        // _renderProgressBar(context),
        // _renderButtons(context),
        // _renderInfo(context),
        // _renderTopButtons(context),
      ],
    );
  }

  Widget _renderTopButtons(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 12,
      right: 12,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FloatingActionButton.small(
            onPressed: () {
              popToRoot(context);
              final model = context.read<AppModel>();
              model.changeTab(0);
            },
            child: const HeroIcon(
              HeroIcons.home,
              solid: true,
              color: Color(0xff5664e2),
            ),
          ),
          FloatingActionButton.small(
            onPressed: () => push(context, const QueuePage()),
            child: const Icon(
              Icons.queue_music,
              color: Color(0xff5664e2),
            ),
          ),
        ],
      ),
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

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal && context.select((_Model v) => v.lyrics.isEmpty)) {
      return Container();
    }

    if (!horizontal && context.select((_Model v) => v.lyricsNew.isEmpty)) {
      return Container();
    }

    final currentPosition = context.select((_Model v) => v.currentPosition);
    final started = context.select(
        (_Model v) => v.currentPosition.inMilliseconds > (v.firstLyricStarts.inMilliseconds - secondsForLyrics));

    final ended = context.select((_Model v) => v.currentPosition.inMilliseconds > v.lyrics.last.endTime + 3000);

    final totalDuration = context.select((_Model v) => v.totalDuration);
    final playing = context.select((_Model v) => v.playerState.playing);

    if (totalDuration == null) return Container();

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/icons/Layer_1-1.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: NewLyrics(
        lyrics: horizontal ? _v(context).lyricsNew : _v(context).lyrics,
        playing: playing,
        currentPosition: currentPosition,
        totalDuration: totalDuration,
        key: ValueKey(started),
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
    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 32,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _renderPrev(context),
          w24(),
          playing ? _renderPause(context) : _renderPlay(context),
          w24(),
          _renderNext(context),
        ],
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderPlay(BuildContext context) {
    final currentId = context.select((_Model v) => v.handler.currentSongId);
    final isPlayLoading = context.select((_Model v) => v.isPlayLoading);

    return Opacity(
      opacity: isPlayLoading ? 0.5 : 1.0,
      child: FloatingActionButton(
        onPressed: isPlayLoading
            ? null
            : () {
                currentId == widget.id ? _v(context).play() : _v(context).start();
              },
        backgroundColor: const Color(0xff5664e2),
        child: const Icon(
          Icons.play_arrow,
        ),
      ),
    );
  }

  Widget _renderPause(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _v(context).pause(),
      backgroundColor: const Color(0xff5664e2),
      child: const Icon(Icons.pause),
    );
  }

  Widget _renderPrev(BuildContext context) {
    final playing = context.select((_Model v) => v.playerState.playing);
    return FloatingActionButton.small(
      onPressed: playing ? () => _v(context).replay() : null,
      backgroundColor: Colors.transparent,
      child: const Icon(
        Icons.skip_previous_sharp,
        color: Color(0xffe2e2e2),
      ),
    );
  }

  Widget _renderNext(BuildContext context) {
    final hasNext = context.select((AppModel v) => v.songs.isNotEmpty);
    // if (!hasNext) {
    //   return const FloatingActionButton.small(
    //     onPressed: null,
    //     child: Icon(Icons.skip_next),
    //   );
    // }

    return FloatingActionButton.small(
      onPressed: () {
        final appModel = context.read<AppModel>();
        if (appModel.songs.isEmpty) {
          _v(context).stop();
          popToRoot(context);
          return;
        }

        if (appModel.songs.length == 1 && appModel.songs[0].id == widget.id) {
          appModel.remove(appModel.songs[0]);
          _v(context).stop();
          popToRoot(context);
          return;
        }

        final queueIdx = appModel.songs.indexWhere((e) => e.id == widget.id);
        if (queueIdx < 0) {
          replace(context, KaraokePage(appModel.songs.first.id, autoPlay: true));
          return;
        }

        final currentSong = appModel.songs[queueIdx];
        final nextSong = appModel.songs[(queueIdx + 1) % appModel.songs.length];
        appModel.remove(currentSong);
        replace(context, KaraokePage(nextSong.id, autoPlay: true));
      },
      backgroundColor: Colors.transparent,
      child: const Icon(
        Icons.skip_next,
        color: Color(0xffe2e2e2),
      ),
    );
  }

  Widget _renderProgressBar(BuildContext context) {
    final totalDuration = context.select((_Model v) => v.totalDuration);
    if (totalDuration == null) return Container();

    final duration = context.select((_Model v) => v.currentPosition);
    final offsetX =
        (MediaQuery.of(context).size.width - pagePaddingVal * 2) * duration.inSeconds / totalDuration.inSeconds;

    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 100,
      left: 0,
      right: 0,
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(right: pagePaddingVal),
              child: Opacity(
                opacity: 1.0,
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: (duration.inMinutes).toString().padLeft(2, '0')),
                    const TextSpan(text: ':'),
                    TextSpan(text: (duration.inSeconds % 60).toString().padLeft(2, '0')),
                    const TextSpan(text: ' | '),
                    TextSpan(text: (totalDuration.inMinutes).toString().padLeft(2, '0')),
                    const TextSpan(text: ':'),
                    TextSpan(text: (totalDuration.inSeconds % 60).toString().padLeft(2, '0')),
                  ]),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal),
            child: Container(
              height: 1,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: Offset(pagePaddingVal + offsetX, -6),
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xff5664e2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderInfo(BuildContext context) {
    final data = context.select((_Model v) => v.data);

    // if (data.data.composer.isEmpty && data.data.author.isEmpty) {
    //   return Container();
    // }

    return Column(
      children: [
        Text(
          'Үг : ${data.data.author.isEmpty ? '-' : data.data.author}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Mulish',
          ),
        ),
        Text(
          'Ая : ${data.data.composer.isEmpty ? '-' : data.data.composer}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Mulish',
          ),
        ),
      ],
    );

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
                    style: const TextStyle(
                      fontFamily: 'MongolianScript',
                      fontSize: 32,
                      color: Colors.white,
                    ),
                  ),
                  // w12(),
                  // Container(
                  //   width: MediaQuery.of(context).size.shortestSide / 2.5,
                  //   height: MediaQuery.of(context).size.shortestSide / 2.5,
                  //   decoration: BoxDecoration(
                  //     borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                  //     image: DecorationImage(
                  //       image: NetworkImage(data.data.singers.first.bigImgUrl),
                  //       fit: BoxFit.cover,
                  //     ),
                  //     border: Border.all(color: Colors.grey, width: 0.1),
                  //     boxShadow: [
                  //       BoxShadow(
                  //         offset: const Offset(0, 2),
                  //         color: Colors.black.withOpacity(0.2),
                  //         spreadRadius: 2,
                  //         blurRadius: 2,
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  w12(),
                  w12(),
                  MongolText(
                    data.data.singers.map((e) => e.nameScript).join("\n"),
                    style: const TextStyle(
                      fontFamily: 'MongolianScript',
                      fontSize: 21,
                      color: Colors.white,
                    ),
                    textAlign: MongolTextAlign.center,
                  ),
                  w12(),
                  if (data.data.authorScript.isNotEmpty)
                    MongolText(
                      'ᠦᢉᠡ: ${data.data.authorScript}',
                      style: const TextStyle(
                        fontFamily: 'MongolianScript',
                        fontSize: 21,
                        color: Colors.white,
                      ),
                      textAlign: MongolTextAlign.center,
                    ),
                  if (data.data.composerScript.isNotEmpty || data.data.authorScript.isNotEmpty) w12(),
                  if (data.data.composerScript.isNotEmpty)
                    MongolText(
                      'ᠠᠶ᠎ᠠ: ${data.data.composerScript}',
                      style: const TextStyle(
                        fontFamily: 'MongolianScript',
                        fontSize: 21,
                        color: Colors.white,
                      ),
                      textAlign: MongolTextAlign.center,
                    ),
                ],
              ),
      ),
    );
  }

  Widget _renderPlayerInfo(BuildContext context) {
    final position = context.select((_Model v) => v.currentPosition);
    final total = context.select((_Model v) => v.totalDuration);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 44),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                width: constraints.maxWidth,
                height: 2,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: const Color(0xffd9d9d9),
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: total == null ? 0 : constraints.maxWidth * position.inSeconds / total.inSeconds,
                        height: 2,
                        decoration: BoxDecoration(
                          color: const Color(0xffa63de5),
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          h12(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                sprintf('%02i:%02i', [
                  position.inMinutes,
                  position.inSeconds.remainder(60),
                ]),
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Mulish',
                ),
              ),
              Text(
                sprintf('%02i:%02i', [
                  total?.inMinutes ?? 0,
                  total?.inSeconds.remainder(60) ?? 0,
                ]),
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Mulish',
                ),
              ),
            ],
          ),
          h12(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _renderPrevButton(context),
              _renderPlayButton(context),
              _renderNextButton(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _renderPlayButton(BuildContext context) {
    final currentId = context.select((_Model v) => v.handler.currentSongId);
    final isPlayLoading = context.select((_Model v) => v.isPlayLoading);
    final isLoading = context.select((_Model v) => v.loading);
    final playing = context.select((_Model v) => v.playerState.playing);

    return GestureDetector(
      onTap: () {
        if (isLoading) return;
        if (isPlayLoading) return;

        if (currentId != widget.id) {
          _v(context).start();
          return;
        }

        if (playing) {
          _v(context).pause();
        } else {
          _v(context).play();
        }
      },
      behavior: HitTestBehavior.translucent,
      child: AnimatedOpacity(
        opacity: isPlayLoading ? 0.5 : 1.0,
        duration: 300.milliseconds,
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(58),
            gradient: const LinearGradient(
              colors: [Color(0xff9643f6), Color(0xff850b87)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                playing ? Icons.pause : Icons.play_arrow,
                size: 32,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderPrevButton(BuildContext context) {
    final playing = context.select((_Model v) => v.playerState.playing);

    return GestureDetector(
      onTap: () {
        if (!playing) return;

        _v(context).replay();
      },
      behavior: HitTestBehavior.translucent,
      child: SizedBox(
        width: 16,
        height: 16,
        child: SvgPicture.asset('assets/icons/previous.svg'),
      ),
    );
  }

  Widget _renderNextButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final appModel = context.read<AppModel>();
        if (appModel.songs.isEmpty) {
          _v(context).stop();
          popToRoot(context);
          return;
        }

        if (appModel.songs.length == 1 && appModel.songs[0].id == widget.id) {
          appModel.remove(appModel.songs[0]);
          _v(context).stop();
          popToRoot(context);
          return;
        }

        final queueIdx = appModel.songs.indexWhere((e) => e.id == widget.id);
        if (queueIdx < 0) {
          replace(
            context,
            KaraokePage(appModel.songs.first.id, autoPlay: true),
          );
          return;
        }

        final currentSong = appModel.songs[queueIdx];
        final nextSong = appModel.songs[(queueIdx + 1) % appModel.songs.length];
        appModel.remove(currentSong);
        replace(context, KaraokePage(nextSong.id, autoPlay: true));
      },
      behavior: HitTestBehavior.translucent,
      child: SizedBox(
        width: 16,
        height: 16,
        child: SvgPicture.asset('assets/icons/next.svg'),
      ),
    );
  }
}
