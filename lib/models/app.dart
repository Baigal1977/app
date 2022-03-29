import 'package:flutter/material.dart';
import 'package:karaoke/services/entities/song/song_detail.dart';
import 'package:supercharged/supercharged.dart';

class AppModel extends ChangeNotifier {
  int tabIdx = 0;
  List<SongDetailResponseData> songs = [];

  static const tabHome = 0;
  static const tabTypes = 1;
  static const tabSongs = 2;
  static const tabSingers = 3;
  static const tabSaved = 4;

  void add(SongDetailResponseData data) {
    songs.add(data);
    notifyListeners();
  }

  void changeTab(int e) {
    Future.delayed(100.milliseconds, () {
      tabIdx = e;
      notifyListeners();
    });
  }
}
