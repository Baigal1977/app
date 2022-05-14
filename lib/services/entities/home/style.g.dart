// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'style.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StyleListResponse _$StyleListResponseFromJson(Map<String, dynamic> json) =>
    StyleListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  StyleListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$StyleListResponseToJson(StyleListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

StyleListResponseData _$StyleListResponseDataFromJson(
        Map<String, dynamic> json) =>
    StyleListResponseData(
      id: json['id'] as int? ?? 0,
      code: json['code'] as String? ?? '',
      data:
          (json['data'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
    );

Map<String, dynamic> _$StyleListResponseDataToJson(
        StyleListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'data': instance.data,
    };
