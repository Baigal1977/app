// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedSongListResponse _$SavedSongListResponseFromJson(
        Map<String, dynamic> json) =>
    SavedSongListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  SavedSongListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$SavedSongListResponseToJson(
        SavedSongListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

SavedSongListResponseData _$SavedSongListResponseDataFromJson(
        Map<String, dynamic> json) =>
    SavedSongListResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      nameScript: json['name_script'] as String? ?? '- Not set -',
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => SongListSingerResponseData.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
      viewCount: json['view_count'] as int? ?? 0,
      playCount: json['play_count'] as int? ?? 0,
    );

Map<String, dynamic> _$SavedSongListResponseDataToJson(
        SavedSongListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_script': instance.nameScript,
      'singers': instance.singers,
      'view_count': instance.viewCount,
      'play_count': instance.playCount,
    };
