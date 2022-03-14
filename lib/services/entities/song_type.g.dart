// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TypeListResponse _$TypeListResponseFromJson(Map<String, dynamic> json) =>
    TypeListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  TypeListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TypeListResponseToJson(TypeListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

TypeListResponseData _$TypeListResponseDataFromJson(
        Map<String, dynamic> json) =>
    TypeListResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      songsCount: json['songs_count'] as int? ?? 0,
    );

Map<String, dynamic> _$TypeListResponseDataToJson(
        TypeListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'songs_count': instance.songsCount,
    };
