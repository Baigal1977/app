class LyricEntry {
  LyricEntry(this.duration, this.text);

  LyricEntry.fromJson(Map<String, dynamic> data) {
    // Some legacy karaoke XMLs have corrupted duration attrs (e.g. 'õº' from
    // a long-ago encoding bug). Fall back to 0 instead of throwing so the
    // whole song's lyrics still load.
    duration = int.tryParse(data['@duration']?.toString() ?? '') ?? 0;
    text = data['\$']?.toString() ?? '';
  }

  late int duration;
  late String text;
}

class Lyric {
  Lyric(this.startTime, this.endTime, this.entries);

  Lyric.fromJson(Map<String, dynamic> data) {
    //print(data);

    startTime = _getMilliseconds(data['@startTime'].toString());
    endTime = _getMilliseconds(data['@endTime'].toString());

    entries = _getEntries(data['entry']);
  }

  late int startTime, endTime;
  late List<LyricEntry> entries;

  int _getMilliseconds(String text) {
    final a = text.split(':');
    final dur = Duration(
      hours: int.parse(a[0]),
      minutes: int.parse(a[1]),
      seconds: int.parse(a[2].split('.').first),
      milliseconds: int.parse(a[2].split('.').last),
    );
    return dur.inMilliseconds;
  }

  List<LyricEntry> _getEntries(items) {
    if (items is! List) return [LyricEntry.fromJson(items)];
    final list = <LyricEntry>[];
    for (var e in items) {
      list.add(LyricEntry.fromJson(e as Map<String, dynamic>));
    }
    return list;
  }
}
