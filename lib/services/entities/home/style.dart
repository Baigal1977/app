import 'package:json_annotation/json_annotation.dart';

part 'style.g.dart';

@JsonSerializable()
class StyleListResponse {
  final List<StyleListResponseData> data;

  const StyleListResponse({
    this.data = const [],
  });

  factory StyleListResponse.fromJson(Map<String, dynamic> json) => _$StyleListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$StyleListResponseToJson(this);
}

@JsonSerializable()
class StyleListResponseData {
  final int id;
  final String code;
  final List<String> data;

  const StyleListResponseData({
    this.id = 0,
    this.code = '',
    this.data = const [],
  });

  factory StyleListResponseData.fromJson(Map<String, dynamic> json) => _$StyleListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$StyleListResponseDataToJson(this);
}
