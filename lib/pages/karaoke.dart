import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/lyrics.dart';
import 'package:gerkaraoke/components/new/song_header_vertical.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/downloads.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/payment_guard.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/user.dart';
import 'package:gerkaraoke/pages/user/plan.dart';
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
import 'package:gerkaraoke/helpers/ext.dart';
import 'package:http/http.dart' as http;
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:screen_protector/screen_protector.dart';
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
  // Sticky: true once playback first reaches the lyrics. Keeps the lyrics view
  // up when seeking back or switching source, instead of flipping to the header.
  bool lyricsBegun = false;
  Duration currentPosition = 0.seconds;
  PlayerState playerState = PlayerState(false, ProcessingState.idle);

  StreamSubscription<Duration>? _subscriptionPosition;
  StreamSubscription<PlayerState>? _subscriptionState;

  Duration? totalDuration;

  bool checkingPayment = false;

  /// True when the current playback source is a local download (offline file).
  /// Such songs are exempt from the 30s payment gate — they were already
  /// downloaded, and offline there's no way to reach the plan page anyway.
  bool playingLocal = false;

  /// false = karaoke/backing track (mp3Url), true = original with vocals.
  bool vocalMode = false;

  /// True while switching source (karaoke↔vocal). `setUrl` briefly reports
  /// position 0, which would jerk the lyrics back to the first line — ignore
  /// position events until the seek-back completes.
  bool _switching = false;

  Duration get firstLyricStarts => Duration(milliseconds: lyrics.isEmpty ? 0 : lyrics.first.startTime);

  /// True when the song ships a distinct Traditional-script XML. The API's
  /// `xml_url` falls back to the Cyrillic XML when there is none — comparing
  /// the URL paths (tokens/expiry differ per signing) detects that. Songs
  /// without real Traditional lyrics must render horizontally even in
  /// bichig mode; rotated-vertical Cyrillic is unreadable.
  bool get hasScriptLyrics {
    final script = data.data.xmlUrl;
    final cyrillic = data.data.xmlUrlNew;
    if (script == null) return false;
    if (cyrillic == null) return true;
    return Uri.parse(script).path != Uri.parse(cyrillic).path;
  }

  _Model(this.context, this.id, this.autoStart) {
    _mounted = true;

    handler = service<AudioPlayerHandler>();

    final api = service<ApiService>();
    api.me().then((value) {
      // Guard every context use after an await — popping the page mid-load
      // otherwise throws "Looking up a deactivated widget's ancestor".
      if (!_mounted) return;
      // Offline, me() resolves to null — don't wipe the cached account that
      // AppModel restored, or the offline entitlement check loses `valid_until`.
      if (value == null) return;
      final appModel = context.read<AppModel>();
      appModel.me = value;

      ApiService.token.then((tokenValue) {
        appModel.token = tokenValue;
      });
    });

    api.styles().then((styleResult) async {
      styles = styleResult;

      data = await api.songDetail(id);
      if (!_mounted) return;
      // Offline (or the fetch failed): songDetail returns an empty response
      // (id 0). Fall back to the detail cached alongside the download so the
      // player, lyrics and header still work with no network.
      if (data.data.id == 0) {
        final cached = await service<DownloadsService>().get(id);
        if (!_mounted) return;
        if (cached != null) data = SongDetailResponse(data: cached.song);
      }
      await loadLyrics();
      if (!_mounted) return;
      loadStyle();

      if (handler.currentSongId == id) subscribe();

      loading = false;
      notifyListeners();

      //if (autoStart) await start();

      if (handler.currentSongId != id) await start();
    });
  }

  Future<void> loadLyrics() async {
    // Prefer the XML cached at download time — the signed network URLs expire
    // and, when offline, aren't reachable at all. Falls back to the URL only
    // when there's no local copy (legacy downloads / online, non-downloaded).
    final downloads = service<DownloadsService>();
    final tradLocal = await downloads.localXmlTrad(id);
    final cyrLocal = await downloads.localXmlCyr(id);

    if (tradLocal != null || data.data.xmlUrl != null) {
      lyrics = await loadLyricsFrom(url: data.data.xmlUrl, localPath: tradLocal);
    }

    if (cyrLocal != null || data.data.xmlUrlNew != null) {
      lyricsNew =
          await loadLyricsFrom(url: data.data.xmlUrlNew, localPath: cyrLocal);
    }
  }

  /// Read a lyric XML from a local cached file (offline) or the network, then
  /// parse it. Returns an empty list on any failure (e.g. an expired/offline
  /// URL) instead of hanging the loader.
  Future<List<Lyric>> loadLyricsFrom({String? url, String? localPath}) async {
    try {
      final String xml;
      if (localPath != null) {
        xml = utf8.decode(await File(localPath).readAsBytes());
      } else if (url != null) {
        final res = await http.get(Uri.parse(url));
        xml = utf8.decode(res.bodyBytes);
      } else {
        return [];
      }
      return parseLyrics(xml);
    } catch (e) {
      print(e);
      return [];
    }
  }

  List<Lyric> parseLyrics(String raw) {
    try {
        final transformer = Xml2Json();
        // Strip UTF-8 BOM (﻿) and U+180E MONGOLIAN VOWEL SEPARATOR before
        // parsing. Xml2Json's underlying parser rejects both:
        //   - BOM at start → "parse error - invalid XML"
        //   - U+180E mid-text → same error (deprecated Unicode char that some
        //     XML parsers refuse). Laravel-served Traditional Mongol XMLs use
        //     it heavily.
        // `raw` is the XML text passed in (from the local cache or network).
        if (raw.startsWith('﻿')) raw = raw.substring(1);
        raw = raw.replaceAll('\u180E', '');
        transformer.parse(raw);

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
  }

  void loadStyle() {
    // parseLyrics fills styleCode from the XML flow; songs whose lyrics
    // failed to parse still carry the genre in the detail response.
    if (styleCode.isEmpty) styleCode = data.data.style;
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

    if (currentPosition.inMilliseconds >= lyrics.first.startTime) {
      lyricsBegun = true;
    }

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
    if (!_mounted) return;
    context.read<AppModel>().currentSongId = data.data.id;
    context.read<AppModel>().currentSong = data.data;

    isPlayLoading = true;
    notifyListeners();

    // Prefer an offline download when present — plays with no network.
    final localPath = await service<DownloadsService>().localPath(data.data.id);
    playingLocal = localPath != null;
    totalDuration = await handler.load(data.data, localPath: localPath);
    Future.delayed(10.milliseconds, () {
      if (!_mounted) return;
      context.read<AppModel>().totalDuration = totalDuration;
    });

    if (!_mounted) return;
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

  /// Scrub to [pos] (clamped to the track length). Wired to the progress bar.
  void seekTo(Duration pos) {
    final total = totalDuration;
    if (total == null) return;
    final clamped = pos < Duration.zero
        ? Duration.zero
        : (pos > total ? total : pos);
    handler.player().seek(clamped);
    currentPosition = clamped;
    notifyListeners();
  }

  /// Toggle karaoke (backing) ↔ vocal (original) track, keeping position.
  Future<void> toggleVocal() async {
    final karaoke = data.data.mp3Url;
    final vocal = data.data.mp3UrlOriginal;
    if (karaoke == null || vocal == null) return;
    vocalMode = !vocalMode;
    notifyListeners();
    _switching = true;
    try {
      await handler.switchSource(vocalMode ? vocal : karaoke);
    } finally {
      _switching = false;
    }
  }

  void subscribe() {
    WakelockPlus.enable();

    _subscriptionPosition?.cancel();
    _subscriptionState?.cancel();

    info('subscribed');

    _subscriptionPosition = handler.player().positionStream.listen((event) {
      if (!_mounted) return;
      // Ignore the transient 0 that setUrl emits during a source switch so the
      // lyrics don't snap back to the first line.
      if (_switching) return;

      GetIt.instance<AppModel>().currentPosition = currentPosition;

      currentPosition = event;
      // Keep the last known duration — during a karaoke↔vocal source switch the
      // player briefly reports null, which would otherwise blank the lyrics.
      final dur = handler.player().duration;
      if (dur != null) totalDuration = dur;

      updateCountdown();

      // 30-second free preview. After the cutoff, unpaid users get paused
      // and routed to the plan page so they can subscribe. Paid users
      // (valid_until in the future) continue uninterrupted. Downloaded songs
      // played from local storage are exempt — they play in full offline.
      if (event > 30.seconds && !checkingPayment && !playingLocal) {
        checkPayment();
      }

      // Fire /play once we've crossed 30s of contiguous playback. Backend
      // dedupes per (songId, identity) within a 5-minute window so retries
      // and re-mounts after a quick skip are safe.
      if (!isPlayPosted && event > 30.seconds) {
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

  // Async load/payment callbacks can land after the player is popped; don't
  // notify a disposed notifier (crashes the element tree).
  @override
  void notifyListeners() {
    if (!_mounted) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _mounted = false;

    WakelockPlus.disable();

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
      if (!showPurchaseUI) {
        // Play build: no in-app purchase surface. Playback stays paused at the
        // 30-second preview cutoff and we send the user back to browsing; they
        // renew their subscription on the karaoke.mn website, out of band.
        _showPreviewEndedDialog();
        return;
      }
      push(context, const PlanPage());
    });
  }

  void _showPreviewEndedDialog() {
    if (!_mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xff1c1c1e),
        content: const Text(
          'Таны сонсох эрх дууссан байна.',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Mulish', color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              pop(context);
            },
            child: const Text(
              'Хаах',
              style: TextStyle(fontFamily: 'Mulish'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> checkPayment() {
    checkingPayment = true;

    final user = context.read<AppModel>().me;
    if (user == null) {
      return pause().whenComplete(() {
        checkingPayment = false;
        push(context, const UserPage());
      });
    }

    // Per-script entitlement: the bichig subscription (WeChat) doesn't unlock
    // Cyrillic playback and vice versa.
    final validUntilRaw = user[validUntilKey(context.read<AppModel>())];
    if (validUntilRaw != null) {
      final validUntil = DateTime.tryParse(validUntilRaw.toString());
      if (validUntil != null && validUntil.isAfter(DateTime.now())) {
        // Paid → release the gate and stay playing.
        checkingPayment = false;
        return Future.value();
      }
    }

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
  void initState() {
    super.initState();
    // Block screenshots / screen recording while the player (lyrics) is open.
    // Android: FLAG_SECURE (fully blocks). iOS: content shows black in captures.
    ScreenProtector.preventScreenshotOn();
  }

  @override
  void dispose() {
    ScreenProtector.preventScreenshotOff();
    AppModel.routeObserver.unsubscribe(this);
    super.dispose();
  }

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
    // Lyrics show as soon as the audio is ready (countdown starts at 0), the
    // header covers the load phase and long intros, and the 3-2-1 timer hands
    // back to the lyrics. lyricsBegun keeps it sticky after that, so seeking /
    // source-switch doesn't flip back to the header.
    final started = context.select((_Model v) =>
        v.lyricsBegun || (v.countdown <= 3 && v.totalDuration != null));
    final author = context.select((_Model v) => v.author);
    final composer = context.select((_Model v) => v.composer);

    return Stack(
      children: [
        // Cycling scenery backdrop only once lyrics begin. The intro keeps the
        // singer header on the plain backdrop (no random image there).
        if (started) _renderBackgroundSlide(context),
        Column(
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
                right: 26,
                top: 26 + MediaQuery.of(context).padding.top,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    renderLeading(context),
                    _renderQueueButton(context),
                  ],
                ),
              ),
            ],
          ),
        ),
        h20(),
        _renderPlayerInfo(context),
        h20(),
        SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ],
    );
  }

  Widget _renderTopButtons(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 12,
      right: 12,
      // Queue control moved to the bottom player controls row
      // (_renderQueueButton) so the top corner near the notch is reserved
      // for the Home navigation only — easier to reach one-handed.
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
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
              style: HeroIconStyle.solid,
              color: Color(0xff5664e2),
            ),
          ),
        ],
      ),
    );
  }

  /// Cycling backdrop behind the lyrics. Prefers the genre's admin-uploaded
  /// image set (song detail `style` = genre slug, matched against /styles);
  /// songs without one keep the bundled static scenery images.
  Widget _renderBackgroundSlide(BuildContext context) {
    final style = context.select((_Model v) => v.style);
    if (style == null || style.data.isEmpty) {
      return const Positioned.fill(child: LyricsBackground());
    }

    return Positioned.fill(
      child: BackgroundImageSlider(images: style.data),
    );
  }

  Widget _renderLyrics(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return Container();

    // Vertical rendering only when the app is in bichig mode AND the song
    // actually has Traditional lyrics; otherwise fall back to the horizontal
    // Cyrillic view (a Cyrillic XML through the vertical renderer comes out
    // as unreadable rotated text).
    final vertical = !context.select((AppModel v) => v.directionHorizontal) &&
        context.select((_Model v) => v.hasScriptLyrics);
    if (context.select(
        (_Model v) => (vertical ? v.lyrics : v.lyricsNew).isEmpty)) {
      return Container();
    }
    if (context.select((_Model v) => v.lyrics.isEmpty)) {
      return Container();
    }

    final currentPosition = context.select((_Model v) => v.currentPosition);
    final started = context.select(
        (_Model v) => v.currentPosition.inMilliseconds > (v.firstLyricStarts.inMilliseconds - secondsForLyrics));

    final ended = context.select((_Model v) => v.currentPosition.inMilliseconds > v.lyrics.last.endTime + 3000);

    final totalDuration = context.select((_Model v) => v.totalDuration);
    final playing = context.select((_Model v) => v.playerState.playing);

    if (totalDuration == null) return Container();

    // No decoration image here — the lyrics sit directly on the player's
    // random scenery backdrop (BackgroundImage), which shows through only once
    // lyrics render (the intro shows the singer header instead).
    return NewLyrics(
      lyrics: vertical ? _v(context).lyrics : _v(context).lyricsNew,
      vertical: vertical,
      playing: playing,
      currentPosition: currentPosition,
      totalDuration: totalDuration,
      key: ValueKey(started),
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
                      'ᠠᠶ ᠠ: ${data.data.composerScript}',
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

  /// Convert an x offset on the progress bar into a seek.
  void _seekFromDx(
      BuildContext context, double dx, double width, Duration? total) {
    if (total == null || width <= 0) return;
    final ratio = (dx / width).clamp(0.0, 1.0);
    context.read<_Model>().seekTo(total * ratio);
  }

  /// Karaoke ↔ vocal (singer) track toggle, shown as an icon in the controls
  /// row. Only tappable when a vocal track exists (`mp3UrlOriginal`); otherwise
  /// an empty slot keeps the row balanced. Crossed-mic = karaoke (no vocals),
  /// mic = the singer's voice is on.
  Widget _renderVocalToggleIcon(BuildContext context) {
    final hasVocal =
        context.select((_Model v) => v.data.data.mp3UrlOriginal) != null;
    if (!hasVocal) return const SizedBox(width: 44);

    final vocal = context.select((_Model v) => v.vocalMode);
    return GestureDetector(
      onTap: () => context.read<_Model>().toggleVocal(),
      behavior: HitTestBehavior.translucent,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(
          vocal ? Icons.mic_rounded : Icons.mic_off_rounded,
          color: vocal ? Colors.white : const Color(0xffa63de5),
          size: 26,
        ),
      ),
    );
  }

  Widget _renderPlayerInfo(BuildContext context) {
    final position = context.select((_Model v) => v.currentPosition);
    final total = context.select((_Model v) => v.totalDuration);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final ratio = (total == null || total.inSeconds == 0)
                  ? 0.0
                  : (position.inSeconds / total.inSeconds).clamp(0.0, 1.0);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _seekFromDx(
                    context, d.localPosition.dx, constraints.maxWidth, total),
                onHorizontalDragUpdate: (d) => _seekFromDx(
                    context, d.localPosition.dx, constraints.maxWidth, total),
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: 24,
                  child: Center(
                    child: SizedBox(
                      width: constraints.maxWidth,
                      height: 4,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              width: constraints.maxWidth * ratio,
                              height: 4,
                              decoration: BoxDecoration(
                                color: const Color(0xffa63de5),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xffa63de5)
                                        .withOpacity(0.35),
                                    blurRadius: 6,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
                  color: Color(0xccffffff),
                  fontFamily: 'Mulish',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                sprintf('%02i:%02i', [
                  total?.inMinutes ?? 0,
                  total?.inSeconds.remainder(60) ?? 0,
                ]),
                style: const TextStyle(
                  color: Color(0xccffffff),
                  fontFamily: 'Mulish',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          h12(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 44),
              _renderPrevButton(context),
              _renderPlayButton(context),
              _renderNextButton(context),
              _renderVocalToggleIcon(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _renderQueueButton(BuildContext context) {
    final count = context.select((AppModel v) => v.songs.length);
    return GestureDetector(
      onTap: () => push(context, const QueuePage()),
      behavior: HitTestBehavior.translucent,
      child: SizedBox(
        width: 52,
        height: 52,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.queue_music,
              color: Colors.white,
              size: 34,
            ),
            if (count > 0)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xff9543f6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      fontFamily: 'Mulish',
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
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
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(66),
            gradient: const LinearGradient(
              colors: [Color(0xff9643f6), Color(0xff850b87)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff9643f6).withOpacity(0.4),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(left: playing ? 0 : 4),
            child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 36,
              color: Colors.white,
            ),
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
      child: const SizedBox(
        width: 44,
        height: 44,
        child: Icon(
          Icons.skip_previous_rounded,
          color: Colors.white,
          size: 36,
        ),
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
      child: const SizedBox(
        width: 44,
        height: 44,
        child: Icon(
          Icons.skip_next_rounded,
          color: Colors.white,
          size: 36,
        ),
      ),
    );
  }
}
