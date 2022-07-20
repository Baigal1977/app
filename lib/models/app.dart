import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supercharged/supercharged.dart';

class AppModel extends ChangeNotifier {
  int tabIdx = 0;
  List<SongDetailResponseData> songs = [];
  bool queuePlaying = false;
  int queueIndex = 0;

  int _currentSongId = 0;

  static const tabHome = 0;
  static const tabTypes = 1;
  static const tabSongs = 2;
  static const tabSingers = 3;
  static const tabSaved = 4;

  AppModel() {
    SharedPreferences.getInstance().then((value) {
      final queueStr = value.getString('queue');
      if (queueStr == null) return;

      songs = (jsonDecode(queueStr) as List).map((e) => SongDetailResponseData.fromJson(e)).toList();
      notifyListeners();
    });
  }

  int get currentSongId => _currentSongId;

  set currentSongId(int e) {
    _currentSongId = e;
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

  void queuePlay(BuildContext context) {
    final song = songs[queueIndex % songs.length];
    push(context, KaraokePage(song.id));
  }
}
