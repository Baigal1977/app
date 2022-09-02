// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SongListResponse _$SongListResponseFromJson(Map<String, dynamic> json) =>
    SongListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  SongListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      links: json['links'] == null
          ? _defaultLinks
          : ResponseLinks.fromJson(json['links'] as Map<String, dynamic>),
      meta: json['meta'] == null
          ? _defaultMeta
          : ResponseMeta.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SongListResponseToJson(SongListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
      'links': instance.links,
      'meta': instance.meta,
    };

SongListResponseData _$SongListResponseDataFromJson(
        Map<String, dynamic> json) =>
    SongListResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      nameScript: json['name_script'] as String? ?? '- Not set -',
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => SongListSingerResponseData.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
      viewCount: json['view_count'] as int? ?? 0,
    );

Map<String, dynamic> _$SongListResponseDataToJson(
        SongListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_script': instance.nameScript,
      'singers': instance.singers,
      'view_count': instance.viewCount,
    };

SongListSingerResponseData _$SongListSingerResponseDataFromJson(
        Map<String, dynamic> json) =>
    SongListSingerResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      nameScript: json['name_script'] as String? ?? '- Not set -',
      smallImageUrl: json['small_img_url'] as String? ?? _defaultImgUrl,
      songsCount: json['songs_count'] as int? ?? 0,
    );

Map<String, dynamic> _$SongListSingerResponseDataToJson(
        SongListSingerResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_script': instance.nameScript,
      'small_img_url': instance.smallImageUrl,
      'songs_count': instance.songsCount,
    };
