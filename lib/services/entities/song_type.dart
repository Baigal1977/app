import 'package:json_annotation/json_annotation.dart';

part 'song_type.g.dart';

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
  final int songsCount;

  TypeListResponseData({
    this.id = 0,
    this.name = '- Not set -',
    this.songsCount = 0,
  });

  factory TypeListResponseData.fromJson(Map<String, dynamic> json) => _$TypeListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$TypeListResponseDataToJson(this);
}
