import 'package:json_annotation/json_annotation.dart';

part 'product.g.dart';

const _defaultImgUrl =
    'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

const _defaultBlurHash = 'LUL;srD%~qt7%iRj%Mof~WxuD%of';

@JsonSerializable()
class ProductListResponse {
  final List<ProductListResponseData> data;

  const ProductListResponse({
    this.data = const [],
  });

  factory ProductListResponse.fromJson(Map<String, dynamic> json) => _$ProductListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProductListResponseToJson(this);
}

@JsonSerializable()
class ProductListResponseData {
  final int id;
  final String name;
  final String nameNew;
  final String url;
  final String hash;
  final List<Map> content;

  const ProductListResponseData({
    this.id = 0,
    this.name = '',
    this.nameNew = '',
    this.url = _defaultImgUrl,
    this.hash = _defaultBlurHash,
    this.content = const [],
  });

  factory ProductListResponseData.fromJson(Map<String, dynamic> json) => _$ProductListResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$ProductListResponseDataToJson(this);
}
