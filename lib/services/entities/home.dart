import 'package:freezed_annotation/freezed_annotation.dart';

part 'home.freezed.dart';

part 'home.g.dart';

const _defaultImgUrl =
    'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

@freezed
abstract class HomeResponse with _$HomeResponse {
  const factory HomeResponse({
    @Default('GerKaraoke') String name,
    @Default([]) List<String> sliders,
    required Songs songs,
    @Default([]) List<Singer> singers,
  }) = _HomeResponse;

  factory HomeResponse.fromJson(Map<String, dynamic> json) => _$HomeResponseFromJson(json);
}

@freezed
abstract class Singer with _$Singer {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Singer({
    @Default(0) int id,
    @Default('') String nameScript,
    @Default(_defaultImgUrl) String smallImageUrl,
    @Default(0) int songsCount,
    @Default(0) int categoriesCount,
  }) = _Singer;

  factory Singer.fromJson(Map<String, dynamic> json) => _$SingerFromJson(json);
}

@freezed
abstract class Songs with _$Songs {
  const factory Songs({
    @Default([]) List<Song> latest,
    @Default([]) List<Song> popular,
  }) = _Songs;

  factory Songs.fromJson(Map<String, dynamic> json) => _$SongsFromJson(json);
}

@freezed
abstract class Song with _$Song {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Song({
    @Default(0) int id,
    @Default('') String nameScript,
    @Default([]) List<Singer> singers,
    @Default(0) int viewCount,
  }) = _Song;

  factory Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);
}
