import 'package:json_annotation/json_annotation.dart';
import 'package:gerkaraoke/services/entities/singer/singer.dart';
import 'package:gerkaraoke/services/entities/type.dart';

part 'song_detail.g.dart';

const _defaultData = SongDetailResponseData();

@JsonSerializable()
class SongDetailResponse {
  final SongDetailResponseData data;

  SongDetailResponse({
    this.data = _defaultData,
  });

  factory SongDetailResponse.fromJson(Map<String, dynamic> json) => _$SongDetailResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SongDetailResponseToJson(this);
}

@JsonSerializable()
class SongDetailResponseData {
  final int id;
  final String name;
  final String nameNew;
  final int viewCount;
  final String? lyrics;
  final List<SingerListResponseData> singers;
  final List<TypeListResponseData> types;
  final String? mp3Url;
  // Original recording with the singer's vocals ("дуучин дуулдаг" mode). Null
  // when only the karaoke/backing track (`mp3Url`) exists.
  final String? mp3UrlOriginal;
  final String? xmlUrl;
  final String? xmlUrlNew;
  final String authorScript;
  final String composerScript;
  final String author;
  final String composer;
  final String style;

  const SongDetailResponseData({
    this.id = 0,
    this.name = '- Not set -',
    this.nameNew = '- Not set -',
    this.viewCount = 0,
    this.lyrics,
    this.singers = const [],
    this.types = const [],
    this.mp3Url,
    this.mp3UrlOriginal,
    this.xmlUrl,
    this.xmlUrlNew,
    this.authorScript = '',
    this.composerScript = '',
    this.author = '',
    this.composer = '',
    this.style = 'Unknown',
  });

  factory SongDetailResponseData.fromJson(Map<String, dynamic> json) => _$SongDetailResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$SongDetailResponseDataToJson(this);
}
