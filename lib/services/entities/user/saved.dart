import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved.g.dart';

@JsonSerializable()
class SavedSongListResponse {
  final List<SavedSongListResponseData> data;

  SavedSongListResponse({
    this.data = const [],
  });

  factory SavedSongListResponse.fromJson(Map<String, dynamic> json) => _$SavedSongListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SavedSongListResponseToJson(this);
}

@JsonSerializable()
class SavedSongListResponseData {
  final int id;
  final String name;
  final String nameScript;
  final List<SongListSingerResponseData> singers;
  final int viewCount;
  final int playCount;

  SavedSongListResponseData({
    this.id = 0,
    this.name = '- Not set -',
    this.nameScript = '- Not set -',
    this.singers = const [],
    this.viewCount = 0,
    this.playCount = 0,
  });

  factory SavedSongListResponseData.fromJson(Map<String, dynamic> json) => _$SavedSongListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$SavedSongListResponseDataToJson(this);
}
