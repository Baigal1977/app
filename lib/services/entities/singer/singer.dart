import 'package:json_annotation/json_annotation.dart';
import 'package:gerkaraoke/services/entities/common.dart';

part 'singer.g.dart';

const _defaultImgUrl = 'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&'
    'ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

const _defaultBlurHash = 'LUL;srD%~qt7%iRj%Mof~WxuD%of';

const _defaultLinks = ResponseLinks();
const _defaultMeta = ResponseMeta();

@JsonSerializable()
class SingerListResponse {
  final List<SingerListResponseData> data;
  ResponseLinks links;
  ResponseMeta meta;

  SingerListResponse({
    this.data = const [],
    this.links = _defaultLinks,
    this.meta = _defaultMeta,
  });

  factory SingerListResponse.fromJson(Map<String, dynamic> json) => _$SingerListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SingerListResponseToJson(this);
}

@JsonSerializable()
class SingerListResponseData {
  int id;
  String name;
  String nameScript;
  String smallImgUrl;
  String smallImgBlurHash;
  String bigImgUrl;
  String bigImgBlurHash;
  int songsCount;

  SingerListResponseData({
    this.id = 0,
    this.name = '- Not set -',
    this.nameScript = '- Not set -',
    this.smallImgUrl = _defaultImgUrl,
    this.smallImgBlurHash = _defaultBlurHash,
    this.bigImgUrl = _defaultImgUrl,
    this.bigImgBlurHash = _defaultBlurHash,
    this.songsCount = 0,
  });

  factory SingerListResponseData.fromJson(Map<String, dynamic> json) => _$SingerListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$SingerListResponseDataToJson(this);
}
