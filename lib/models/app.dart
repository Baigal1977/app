import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:gerkaraoke/services/entities/user/saved.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supercharged/supercharged.dart';

class AppModel extends ChangeNotifier {
  int tabIdx = 0;
  List<SongDetailResponseData> songs = [];
  bool queuePlaying = false;
  int queueIndex = 0;

  int _currentSongId = 0;

  SavedSongListResponse? savedItems;

  bool _isLight = true;

  Axis _direction = Axis.horizontal;

  static const tabHome = 0;
  static const tabSongs = 1;
  static const tabSingers = 2;
  static const tabSaved = 3;
  static const tabTypes = 4;

  String? _token;
  Map? _me;

  String? get token => _token;

  Map? get me => _me;

  bool get isLight => _isLight;

  set isLight(bool e) {
    _isLight = e;
    notifyListeners();
  }

  Axis get direction => _direction;

  bool get directionHorizontal => _direction == Axis.horizontal;

  set direction(Axis e) {
    _direction = e;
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

  AppModel() {
    SharedPreferences.getInstance().then((value) {
      final queueStr = value.getString('queue');
      if (queueStr != null) {
        songs = (jsonDecode(queueStr) as List)
            .map((e) => SongDetailResponseData.fromJson(e))
            .toList();
        notifyListeners();
      }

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
  }

  int get currentSongId => _currentSongId;

  set currentSongId(int e) {
    _currentSongId = e;
    notifyListeners();
  }

  void setSavedItems(SavedSongListResponse? e) {
    savedItems = e;
    notifyListeners();
  }

  void changeTab(int e) {
    Future.delayed(100.milliseconds, () {
      tabIdx = e;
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

  void queuePlay(BuildContext context) {
    final song = songs[queueIndex % songs.length];
    push(context, KaraokePage(song.id));
  }
}
