import 'package:json_annotation/json_annotation.dart';

part 'type.g.dart';

const _defaultImgUrl = 'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&'
    'ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

const _defaultBlurHash = 'LUL;srD%~qt7%iRj%Mof~WxuD%of';

@JsonSerializable()
class TypeListResponse {
  final List<TypeListResponseData> data;

  TypeListResponse({
    this.data = const [],
  });

  factory TypeListResponse.fromJson(Map<String, dynamic> json) => _$TypeListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TypeListResponseToJson(this);
}

@JsonSerializable()
class TypeListResponseData {
  final int id;
  final String name;
  final String nameNew;
  final String imageUrl;
  final String imageBlurHash;
  final int songsCount;

  TypeListResponseData({
    this.id = 0,
    this.name = '- Not set -',
    this.nameNew = '- Not set -',
    this.songsCount = 0,
    this.imageUrl = _defaultImgUrl,
    this.imageBlurHash = _defaultBlurHash,
  });

  factory TypeListResponseData.fromJson(Map<String, dynamic> json) => _$TypeListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$TypeListResponseDataToJson(this);
}
