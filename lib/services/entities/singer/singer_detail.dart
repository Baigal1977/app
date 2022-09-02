import 'package:json_annotation/json_annotation.dart';

part 'singer_detail.g.dart';

const _defaultImgUrl = 'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&'
    'ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

const _defaultBlurHash = 'LUL;srD%~qt7%iRj%Mof~WxuD%of';

const _defaultData = SingerDetailResponseData();
const _defaultImagesData = SingerDetailResponseDataImages();
const _defaultBlurHashData = SingerDetailResponseDataBlurHash();

@JsonSerializable()
class SingerDetailResponse {
  final SingerDetailResponseData data;

  SingerDetailResponse({
    this.data = _defaultData,
  });

  factory SingerDetailResponse.fromJson(Map<String, dynamic> json) => _$SingerDetailResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SingerDetailResponseToJson(this);
}

@JsonSerializable()
class SingerDetailResponseData {
  final int id;
  final SingerDetailResponseDataImages images;
  final SingerDetailResponseDataBlurHash blurHash;
  final String name;
  final String nameNew;
  final int songsCount;
  final List<SingerDetailResponseDataSongs> songs;

  const SingerDetailResponseData({
    this.id = 0,
    this.name = '- Not set -',
    this.nameNew = '- Not set -',
    this.images = _defaultImagesData,
    this.blurHash = _defaultBlurHashData,
    this.songs = const [],
    this.songsCount = 0,
  });

  factory SingerDetailResponseData.fromJson(Map<String, dynamic> json) => _$SingerDetailResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$SingerDetailResponseDataToJson(this);
}

@JsonSerializable()
class SingerDetailResponseDataImages {
  final String small;
  final String big;

  const SingerDetailResponseDataImages({
    this.small = _defaultImgUrl,
    this.big = _defaultImgUrl,
  });

  factory SingerDetailResponseDataImages.fromJson(Map<String, dynamic> json) =>
      _$SingerDetailResponseDataImagesFromJson(json);

  Map<String, dynamic> toJson() => _$SingerDetailResponseDataImagesToJson(this);
}

@JsonSerializable()
class SingerDetailResponseDataBlurHash {
  final String small;
  final String big;

  const SingerDetailResponseDataBlurHash({
    this.small = _defaultBlurHash,
    this.big = _defaultBlurHash,
  });

  factory SingerDetailResponseDataBlurHash.fromJson(Map<String, dynamic> json) =>
      _$SingerDetailResponseDataBlurHashFromJson(json);

  Map<String, dynamic> toJson() => _$SingerDetailResponseDataBlurHashToJson(this);
}

@JsonSerializable()
class SingerDetailResponseDataSongs {
  final int id;
  final String name;
  final String nameScript;
  final int viewCount;

  const SingerDetailResponseDataSongs({
    this.id = 0,
    this.name = '- Not set -',
    this.nameScript = '- Not set -',
    this.viewCount = 0,
  });

  factory SingerDetailResponseDataSongs.fromJson(Map<String, dynamic> json) =>
      _$SingerDetailResponseDataSongsFromJson(json);

  Map<String, dynamic> toJson() => _$SingerDetailResponseDataSongsToJson(this);
}
