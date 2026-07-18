import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gerkaraoke/services/entities/song/song_detail.dart';

/// One downloaded song: the full detail (for the offline list/player) + the
/// stored file NAMES for the mp3 and the two lyric XMLs. We persist bare file
/// names, not absolute paths — the app's documents-directory container UUID can
/// change (iOS reinstall / OS migration), which would break any absolute path
/// saved earlier. Paths are re-resolved against the current documents dir at
/// read time (see [DownloadsService]).
class DownloadedSong {
  final SongDetailResponseData song;

  /// mp3 file name, e.g. `2000270.mp3`. Legacy entries may hold a full absolute
  /// path here — read accessors take the basename, so both forms resolve.
  final String mp3Path;

  /// Cached lyric XML file names (Traditional / Cyrillic). Null for legacy
  /// entries downloaded before XML caching, or when the song has no XML for
  /// that script — the player then falls back to the network URL when online.
  final String? xmlTradPath;
  final String? xmlCyrPath;

  /// When it was downloaded (epoch millis). 0 for legacy entries saved before
  /// this was tracked — they sort to the bottom.
  final int downloadedAt;

  DownloadedSong(
    this.song,
    this.mp3Path, {
    this.xmlTradPath,
    this.xmlCyrPath,
    this.downloadedAt = 0,
  });

  Map<String, dynamic> toJson() => {
        'song': song.toJson(),
        'path': mp3Path,
        'xmlTradPath': xmlTradPath,
        'xmlCyrPath': xmlCyrPath,
        'downloadedAt': downloadedAt,
      };

  factory DownloadedSong.fromJson(Map<String, dynamic> j) => DownloadedSong(
        SongDetailResponseData.fromJson(j['song'] as Map<String, dynamic>),
        j['path'] as String,
        xmlTradPath: j['xmlTradPath'] as String?,
        xmlCyrPath: j['xmlCyrPath'] as String?,
        downloadedAt: (j['downloadedAt'] as int?) ?? 0,
      );
}

/// Song download + offline store. Metadata lives in SharedPreferences (key
/// `downloads`); the karaoke/backing mp3 and lyric XMLs are saved under the app
/// documents dir. The player prefers a local file when one exists (see
/// AudioPlayerHandler and karaoke.dart).
class DownloadsService {
  static const _key = 'downloads';

  Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/downloads');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Resolve a stored file name (or a legacy absolute path) to an absolute path
  /// under the CURRENT documents dir, and return it only if the file exists.
  Future<String?> _resolve(String? stored) async {
    if (stored == null) return null;
    final dir = await _dir();
    final path = '${dir.path}/${stored.split('/').last}';
    return await File(path).exists() ? path : null;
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

  /// The stored entry (metadata only — the file may or may not still exist).
  /// Used by the player as an offline fallback for the song detail.
  Future<DownloadedSong?> get(int id) async => (await _load())[id.toString()];

  /// Local mp3 path if the song is downloaded AND the file still exists.
  Future<String?> localPath(int id) async =>
      _resolve((await _load())[id.toString()]?.mp3Path);

  /// Cached Traditional-script lyric XML path, if present on disk.
  Future<String?> localXmlTrad(int id) async =>
      _resolve((await _load())[id.toString()]?.xmlTradPath);

  /// Cached Cyrillic lyric XML path, if present on disk.
  Future<String?> localXmlCyr(int id) async =>
      _resolve((await _load())[id.toString()]?.xmlCyrPath);

  /// Downloaded songs, newest download first.
  Future<List<DownloadedSong>> list() async {
    final items = (await _load()).values.toList();
    items.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return items;
  }

  /// Download the karaoke/backing track + lyric XMLs to local storage. Throws
  /// only when the mp3 (the essential part) fails; a failed XML fetch is
  /// tolerated (the song still plays, lyrics just fall back to the network).
  Future<void> download(SongDetailResponseData song) async {
    final url = song.mp3Url;
    if (url == null) throw Exception('Татах аудио алга');
    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception('Татаж чадсангүй (${res.statusCode})');
    }
    // Guard against a "successful" but empty/garbage body (e.g. an expired
    // signed URL that returns a 200 error page): saving it would look like a
    // finished download yet fail silently when played offline.
    if (res.bodyBytes.length < 1024) {
      throw Exception('Татаж чадсангүй (дутуу файл)');
    }
    final dir = await _dir();
    final mp3Name = '${song.id}.mp3';
    await File('${dir.path}/$mp3Name').writeAsBytes(res.bodyBytes);

    final xmlTradName = await _saveXml(dir, song.id, 'trad', song.xmlUrl);
    final xmlCyrName = await _saveXml(dir, song.id, 'cyr', song.xmlUrlNew);

    final map = await _load();
    map[song.id.toString()] = DownloadedSong(
      song,
      mp3Name,
      xmlTradPath: xmlTradName,
      xmlCyrPath: xmlCyrName,
      downloadedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _save(map);
  }

  /// Fetch and store one lyric XML. Returns the stored file name, or null when
  /// there is no URL or the fetch fails (kept non-fatal — see [download]).
  Future<String?> _saveXml(
    Directory dir,
    int id,
    String suffix,
    String? url,
  ) async {
    if (url == null) return null;
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode != 200) return null;
      final name = '${id}_$suffix.xml';
      await File('${dir.path}/$name').writeAsBytes(res.bodyBytes);
      return name;
    } catch (_) {
      return null;
    }
  }

  Future<void> remove(int id) async {
    final map = await _load();
    final d = map.remove(id.toString());
    if (d != null) {
      for (final name in [d.mp3Path, d.xmlTradPath, d.xmlCyrPath]) {
        final path = await _resolve(name);
        if (path != null) await File(path).delete();
      }
    }
    await _save(map);
  }
}
