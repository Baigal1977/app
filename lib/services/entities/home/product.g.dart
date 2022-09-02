// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductListResponse _$ProductListResponseFromJson(Map<String, dynamic> json) =>
    ProductListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  ProductListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ProductListResponseToJson(
        ProductListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

ProductListResponseData _$ProductListResponseDataFromJson(
        Map<String, dynamic> json) =>
    ProductListResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      nameNew: json['name_new'] as String? ?? '',
      url: json['url'] as String? ?? _defaultImgUrl,
      hash: json['hash'] as String? ?? _defaultBlurHash,
      content: (json['content'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ProductListResponseDataToJson(
        ProductListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_new': instance.nameNew,
      'url': instance.url,
      'hash': instance.hash,
      'content': instance.content,
    };
