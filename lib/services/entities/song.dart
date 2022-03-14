import 'package:json_annotation/json_annotation.dart';
import 'package:karaoke/services/entities/common.dart';

part 'song.g.dart';

const _defaultImgUrl = 'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&'
    'ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

const _defaultLinks = ResponseLinks();
const _defaultMeta = ResponseMeta();

@JsonSerializable()
class SongListResponse {
  final List<SongListResponseData> data;
  ResponseLinks links;
  ResponseMeta meta;

  SongListResponse({
    this.data = const [],
    this.links = _defaultLinks,
    this.meta = _defaultMeta,
  });

  factory SongListResponse.fromJson(Map<String, dynamic> json) => _$SongListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SongListResponseToJson(this);
}

@JsonSerializable()
class SongListResponseData {
  final int id;
  final String nameScript;
  final List<SongListSingerResponseData> singers;
  final int viewCount;

  SongListResponseData({
    this.id = 0,
    this.nameScript = '- Not set -',
    this.singers = const [],
    this.viewCount = 0,
  });

  factory SongListResponseData.fromJson(Map<String, dynamic> json) => _$SongListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$SongListResponseDataToJson(this);
}

@JsonSerializable()
class SongListSingerResponseData {
  final int id;
  final String nameScript;

  @JsonKey(name: 'small_img_url')
  final String smallImageUrl;
  final int songsCount;
  final int categoriesCount;

  SongListSingerResponseData({
    this.id = 0,
    this.nameScript = '- Not set -',
    this.smallImageUrl = _defaultImgUrl,
    this.songsCount = 0,
    this.categoriesCount = 0,
  });

  factory SongListSingerResponseData.fromJson(Map<String, dynamic> json) => _$SongListSingerResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$SongListSingerResponseDataToJson(this);
}
