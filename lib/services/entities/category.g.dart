// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryListResponse _$CategoryListResponseFromJson(
        Map<String, dynamic> json) =>
    CategoryListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  CategoryListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$CategoryListResponseToJson(
        CategoryListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

CategoryListResponseData _$CategoryListResponseDataFromJson(
        Map<String, dynamic> json) =>
    CategoryListResponseData(
      id: json['id'] as int? ?? 0,
      nameScript: json['name_script'] as String? ?? '- Not set -',
    );

Map<String, dynamic> _$CategoryListResponseDataToJson(
        CategoryListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name_script': instance.nameScript,
    };
