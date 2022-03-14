// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SongTypeListResponse _$SongTypeListResponseFromJson(
        Map<String, dynamic> json) =>
    SongTypeListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  SongTypeListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$SongTypeListResponseToJson(
        SongTypeListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

SongTypeListResponseData _$SongTypeListResponseDataFromJson(
        Map<String, dynamic> json) =>
    SongTypeListResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      songsCount: json['songs_count'] as int? ?? 0,
    );

Map<String, dynamic> _$SongTypeListResponseDataToJson(
        SongTypeListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'songs_count': instance.songsCount,
    };
