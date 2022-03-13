// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'home.freezed.dart';

part 'home.g.dart';

const _defaultImgUrl =
    'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

@freezed
class HomeResponse with _$HomeResponse {
  const factory HomeResponse({
    @Default('GerKaraoke') String name,
    @Default([]) List<String> sliders,
    required HomeSongs songs,
    @Default([]) List<HomeSinger> singers,
  }) = _HomeResponse;

  factory HomeResponse.fromJson(Map<String, dynamic> json) =>
      _$HomeResponseFromJson(json);
}

@freezed
class HomeSinger with _$HomeSinger {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomeSinger({
    @Default(0) int id,
    @Default('') String nameScript,
    @Default(_defaultImgUrl) String smallImageUrl,
    @Default(0) int songsCount,
    @Default(0) int categoriesCount,
  }) = _HomeSinger;

  factory HomeSinger.fromJson(Map<String, dynamic> json) =>
      _$HomeSingerFromJson(json);
}

@freezed
class HomeSongs with _$HomeSongs {
  const factory HomeSongs({
    @Default([]) List<HomeSong> latest,
    @Default([]) List<HomeSong> popular,
  }) = _HomeSongs;

  factory HomeSongs.fromJson(Map<String, dynamic> json) =>
      _$HomeSongsFromJson(json);
}

@freezed
class HomeSong with _$HomeSong {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomeSong({
    @Default(0) int id,
    @Default('') String nameScript,
    @Default([]) List<HomeSinger> singers,
    @Default(0) int viewCount,
  }) = _HomeSong;

  factory HomeSong.fromJson(Map<String, dynamic> json) =>
      _$HomeSongFromJson(json);
}
