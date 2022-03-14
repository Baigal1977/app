import 'package:json_annotation/json_annotation.dart';

part 'song_type.g.dart';

@JsonSerializable()
class SongTypeListResponse {
  final List<SongTypeListResponseData> data;

  SongTypeListResponse({
    this.data = const [],
  });

  factory SongTypeListResponse.fromJson(Map<String, dynamic> json) => _$SongTypeListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SongTypeListResponseToJson(this);
}

@JsonSerializable()
class SongTypeListResponseData {
  final int id;
  final String name;
  final int songsCount;

  SongTypeListResponseData({
    this.id = 0,
    this.name = '- Not set -',
    this.songsCount = 0,
  });

  factory SongTypeListResponseData.fromJson(Map<String, dynamic> json) => _$SongTypeListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$SongTypeListResponseDataToJson(this);
}
