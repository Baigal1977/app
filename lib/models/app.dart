import 'package:flutter/material.dart';
import 'package:karaoke/services/entities/song/song_detail.dart';

class AppModel extends ChangeNotifier {
  List<SongDetailResponseData> songs = [];

  void add(SongDetailResponseData data) {
    songs.add(data);
    notifyListeners();
  }
}
