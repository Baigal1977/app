import 'package:json_annotation/json_annotation.dart';

part 'home.g.dart';

const _defaultImgUrl =
    'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

const _defaultBlurHash = 'LUL;srD%~qt7%iRj%Mof~WxuD%of';

@JsonSerializable()
class HomeResponse {
  String name;
  List<String> sliders;
  HomeSongs songs;
  List<HomeSinger> singers;

  HomeResponse({
    this.name = 'GerKaraoke',
    this.sliders = const [],
    this.songs = const HomeSongs(),
    this.singers = const [],
  });

  factory HomeResponse.fromJson(Map<String, dynamic> json) => _$HomeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HomeResponseToJson(this);
}

@JsonSerializable()
class HomeSinger {
  final int id;
  final String nameScript;

  @JsonKey(name: 'small_img_url')
  final String smallImageUrl;

  @JsonKey(name: 'small_img_blur_hash')
  final String smallImageBlurHash;

  final int songsCount;

  HomeSinger({
    this.id = 0,
    this.nameScript = '',
    this.smallImageUrl = _defaultImgUrl,
    this.smallImageBlurHash = _defaultBlurHash,
    this.songsCount = 0,
  });

  factory HomeSinger.fromJson(Map<String, dynamic> json) => _$HomeSingerFromJson(json);

  Map<String, dynamic> toJson() => _$HomeSingerToJson(this);
}

@JsonSerializable()
class HomeSongs {
  final List<HomeSong> latest;
  final List<HomeSong> popular;

  const HomeSongs({
    this.latest = const [],
    this.popular = const [],
  });

  factory HomeSongs.fromJson(Map<String, dynamic> json) => _$HomeSongsFromJson(json);

  Map<String, dynamic> toJson() => _$HomeSongsToJson(this);
}

@JsonSerializable()
class HomeSong {
  final int id;
  final String nameScript;
  final List<HomeSinger> singers;
  final int viewCount;

  HomeSong({
    this.id = 0,
    this.nameScript = '',
    this.singers = const [],
    this.viewCount = 0,
  });

  factory HomeSong.fromJson(Map<String, dynamic> json) => _$HomeSongFromJson(json);

  Map<String, dynamic> toJson() => _$HomeSongToJson(this);
}
