import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gerkaraoke/services/entities/song/song_detail.dart';

/// One downloaded song: the full detail (for the offline list/player) + the
/// local mp3 path.
class DownloadedSong {
  final SongDetailResponseData song;
  final String mp3Path;

  /// When it was downloaded (epoch millis). 0 for legacy entries saved before
  /// this was tracked — they sort to the bottom.
  final int downloadedAt;

  DownloadedSong(this.song, this.mp3Path, {this.downloadedAt = 0});

  Map<String, dynamic> toJson() =>
      {'song': song.toJson(), 'path': mp3Path, 'downloadedAt': downloadedAt};

  factory DownloadedSong.fromJson(Map<String, dynamic> j) => DownloadedSong(
        SongDetailResponseData.fromJson(j['song'] as Map<String, dynamic>),
        j['path'] as String,
        downloadedAt: (j['downloadedAt'] as int?) ?? 0,
      );
}

/// Song download + offline store. Metadata lives in SharedPreferences (key
/// `downloads`); the karaoke/backing mp3 is saved under the app documents dir.
/// The player prefers a local file when one exists (see AudioPlayerHandler).
class DownloadsService {
  static const _key = 'downloads';

  Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/downloads');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<Map<String, DownloadedSong>> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      final out = <String, DownloadedSong>{};
      for (final e in list) {
        final d = DownloadedSong.fromJson(e);
        out[d.song.id.toString()] = d;
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _save(Map<String, DownloadedSong> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(map.values.map((e) => e.toJson()).toList()),
    );
  }

  Future<bool> isDownloaded(int id) async =>
      (await _load()).containsKey(id.toString());

  /// Local mp3 path if the song is downloaded AND the file still exists.
  Future<String?> localPath(int id) async {
    final d = (await _load())[id.toString()];
    if (d == null) return null;
    return await File(d.mp3Path).exists() ? d.mp3Path : null;
  }

  /// Downloaded songs, newest download first.
  Future<List<DownloadedSong>> list() async {
    final items = (await _load()).values.toList();
    items.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return items;
  }

  /// Download the karaoke/backing track to local storage. Throws on failure.
  Future<void> download(SongDetailResponseData song) async {
    final url = song.mp3Url;
    if (url == null) throw Exception('Татах аудио алга');
    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception('Татаж чадсангүй (${res.statusCode})');
    }
    final dir = await _dir();
    final file = File('${dir.path}/${song.id}.mp3');
    await file.writeAsBytes(res.bodyBytes);

    final map = await _load();
    map[song.id.toString()] = DownloadedSong(
      song,
      file.path,
      downloadedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _save(map);
  }

  Future<void> remove(int id) async {
    final map = await _load();
    final d = map.remove(id.toString());
    if (d != null) {
      final f = File(d.mp3Path);
      if (await f.exists()) await f.delete();
    }
    await _save(map);
  }
}
