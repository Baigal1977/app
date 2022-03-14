import 'package:json_annotation/json_annotation.dart';

part 'category.g.dart';

@JsonSerializable()
class CategoryListResponse {
  final List<CategoryListResponseData> data;

  CategoryListResponse({
    this.data = const [],
  });

  factory CategoryListResponse.fromJson(Map<String, dynamic> json) => _$CategoryListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryListResponseToJson(this);
}

@JsonSerializable()
class CategoryListResponseData {
  final int id;
  final String nameScript;

  CategoryListResponseData({
    this.id = 0,
    this.nameScript = '- Not set -',
  });

  factory CategoryListResponseData.fromJson(Map<String, dynamic> json) => _$CategoryListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryListResponseDataToJson(this);
}
