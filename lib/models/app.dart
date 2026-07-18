import 'dart:async';
import 'dart:convert';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:gerkaraoke/services/entities/user/saved.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gerkaraoke/helpers/ext.dart';

class AppModel extends ChangeNotifier {
  int tabIdx = 0;
  List<SongDetailResponseData> songs = [];
  bool queuePlaying = false;
  int queueIndex = 0;

  int _currentSongId = 0;
  SongDetailResponseData? _currentSong;
  Duration? _currentPosition;
  Duration? _totalDuration;

  SavedSongListResponse? savedItems;

  bool _isLight = true;

  bool _isHome = true;

  bool _showNowPlaying = false;

  /// True when the app booted without a working network connection. Set by the
  /// root gate; the offline home screen and the player read it (a downloaded
  /// song plays in full offline instead of hitting the 30s payment gate).
  bool _offline = false;

  Axis _direction = Axis.horizontal;

  static const tabHome = 0;
  static const tabSongs = 1;
  static const tabSingers = 2;
  static const tabSaved = 3;
  static const tabTypes = 4;

  String? _token;
  Map? _me;

  /// Set once an authenticated request returned 401 (token expired). Blocks the
  /// optimistic cached-user restore below from racing back in and resurrecting
  /// the dead session after we've torn it down.
  bool _sessionKilled = false;

  static RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();

  String? get token => _token;

  Map? get me => _me;

  bool get isLight => _isLight;

  set isLight(bool e) {
    _isLight = e;
    notifyListeners();
  }

  Axis get direction => _direction;

  bool get directionHorizontal => _direction == Axis.horizontal;

  bool get isHome => _isHome;

  bool get offline => _offline;

  set offline(bool e) {
    _offline = e;
    notifyListeners();
  }

  final tabIndexSubject = BehaviorSubject<int>();

  /// Emits when the script mode (direction) changes so list models can
  /// refetch with/without `script=traditional`. PublishSubject on purpose —
  /// no replay, late subscribers already fetch with the right ApiService.script.
  final directionSubject = PublishSubject<Axis>();

  set isHome(bool e) {
    _isHome = e;
    notifyListeners();
  }

  bool get showNowPlaying => _showNowPlaying;

  set showNowPlaying(bool value) {
    _showNowPlaying = value;
    notifyListeners();
  }

  Duration? get currentPosition => _currentPosition;

  set currentPosition(Duration? value) {
    _currentPosition = value;
    notifyListeners();
  }

  Duration? get totalDuration => _totalDuration;

  set totalDuration(Duration? value) {
    print('total');
    print(value);
    _totalDuration = value;
    notifyListeners();
  }

  set direction(Axis e) {
    _direction = e;
    // Vertical = Mongol-bichig mode → ask API to hide Cyrillic-only rows.
    // Backend also routes payment by this: traditional → WeChat, else QPay.
    ApiService.script = e == Axis.vertical ? 'traditional' : null;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('direction', e == Axis.vertical ? 'vertical' : 'horizontal');
    });
    directionSubject.add(e);
    notifyListeners();
  }

  set token(String? e) {
    _token = e;
    notifyListeners();
  }

  set me(Map? e) {
    _me = e;
    notifyListeners();
  }

  void logout() {
    _token = null;
    _me = null;

    ApiService.logout();

    notifyListeners();
  }

  /// A saved token came back 401 → it's expired/invalid. Drop the session so the
  /// UI returns to the logged-out state and the user can sign in again; their
  /// data (favorites, payment history, entitlement) then loads with a fresh
  /// token. No-op if already signed out. Offline failures are SocketExceptions,
  /// not 401s, so this never fires from a dropped connection.
  void _onUnauthorized() {
    _sessionKilled = true;
    if (_token == null && _me == null) return;
    logout();
  }

  AppModel() {
    // Wire session-expiry BEFORE any authenticated request fires below.
    ApiService.onUnauthorized = _onUnauthorized;

    SharedPreferences.getInstance().then((value) {
      final queueStr = value.getString('queue');
      if (queueStr != null) {
        songs = (jsonDecode(queueStr) as List).map((e) => SongDetailResponseData.fromJson(e)).toList();
        notifyListeners();
      }

      final savedDirection = value.getString('direction');
      if (savedDirection == 'vertical') {
        _direction = Axis.vertical;
        ApiService.script = 'traditional';
        // Tab models may have already fetched (this prefs read is async and
        // races their constructors) — tell them to refetch filtered.
        directionSubject.add(Axis.vertical);
        notifyListeners();
      }

      // Restore the previously-logged-in account from the local cache first, so
      // a user with a saved session stays signed in even with no network. The
      // network refresh below overwrites this when it succeeds; when it fails
      // (offline) the cached account is kept instead of logging the user out.
      ApiService.token.then((tokenValue) {
        if (tokenValue == null) return;
        ApiService.user.then((cachedUser) {
          if (cachedUser == null) return;
          if (_me != null) return;
          // The network me() below may have already 401'd and torn the session
          // down — don't restore a dead account over it.
          if (_sessionKilled) return;
          _token = tokenValue;
          _me = cachedUser;
          notifyListeners();
        });
      });

      final api = service<ApiService>();
      api.me().then((value) {
        info(value);
        if (value == null) return;

        ApiService.token.then((tokenValue) {
          me = value;
          token = tokenValue;
          notifyListeners();
        });
      });

      api.saved().then((value) {
        savedItems = value;
        notifyListeners();
      });
    });

    final handler = service<AudioPlayerHandler>();

    handler.player().playerStateStream.listen((value) {
      if (value.processingState == ProcessingState.completed) {
        _currentPosition = 0.seconds;
        _currentSongId = 0;
        notifyListeners();
      }
    });
  }

  int get currentSongId => _currentSongId;

  SongDetailResponseData? get currentSong => _currentSong;

  set currentSongId(int e) {
    _currentSongId = e;
    notifyListeners();
  }

  set currentSong(SongDetailResponseData? e) {
    _currentSong = e;
    notifyListeners();
  }

  void setSavedItems(SavedSongListResponse? e) {
    savedItems = e;
    notifyListeners();
  }

  void changeTab(int e) {
    Future.delayed(100.milliseconds, () {
      tabIdx = e;

      tabIndexSubject.add(e);

      notifyListeners();
    });
  }

  void add(SongDetailResponseData data) {
    songs.add(data);
    notifyListeners();

    SharedPreferences.getInstance().then((value) {
      value.setString('queue', jsonEncode(songs));
    });
  }

  void remove(SongDetailResponseData data) {
    songs.removeWhere((e) => e.id == data.id);
    notifyListeners();

    SharedPreferences.getInstance().then((value) {
      value.setString('queue', jsonEncode(songs));
    });
  }

  void removeById(int id) {
    songs.removeWhere((e) => e.id == id);
    notifyListeners();

    SharedPreferences.getInstance().then((value) {
      value.setString('queue', jsonEncode(songs));
    });
  }

  /// Move the song at [oldIndex] to [newIndex] in the queue.
  /// Flutter's [ReorderableListView] gives a post-removal `newIndex` —
  /// adjust by `-1` when dragging downwards before inserting.
  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= songs.length) return;
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    if (target < 0) target = 0;
    if (target >= songs.length) target = songs.length - 1;
    if (target == oldIndex) return;

    final item = songs.removeAt(oldIndex);
    songs.insert(target, item);
    notifyListeners();

    SharedPreferences.getInstance().then((value) {
      value.setString('queue', jsonEncode(songs));
    });
  }

  void queuePlay(BuildContext context) {
    final song = songs[queueIndex % songs.length];
    push(context, KaraokePage(song.id));
  }
}
