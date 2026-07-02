// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SongDetailResponse _$SongDetailResponseFromJson(Map<String, dynamic> json) =>
    SongDetailResponse(
      data: json['data'] == null
          ? _defaultData
          : SongDetailResponseData.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SongDetailResponseToJson(SongDetailResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

SongDetailResponseData _$SongDetailResponseDataFromJson(
        Map<String, dynamic> json) =>
    SongDetailResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      nameNew: json['name_new'] as String? ?? '- Not set -',
      viewCount: json['view_count'] as int? ?? 0,
      lyrics: json['lyrics'] as String?,
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) =>
                  SingerListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      types: (json['types'] as List<dynamic>?)
              ?.map((e) =>
                  TypeListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      mp3Url: json['mp3_url'] as String?,
      mp3UrlOriginal: json['mp3_url_original'] as String?,
      xmlUrl: json['xml_url'] as String?,
      xmlUrlNew: json['xml_url_new'] as String?,
      authorScript: json['author_script'] as String? ?? '',
      composerScript: json['composer_script'] as String? ?? '',
      author: json['author'] as String? ?? '',
      composer: json['composer'] as String? ?? '',
      style: json['style'] as String? ?? 'Unknown',
    );

Map<String, dynamic> _$SongDetailResponseDataToJson(
        SongDetailResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_new': instance.nameNew,
      'view_count': instance.viewCount,
      'lyrics': instance.lyrics,
      'singers': instance.singers,
      'types': instance.types,
      'mp3_url': instance.mp3Url,
      'mp3_url_original': instance.mp3UrlOriginal,
      'xml_url': instance.xmlUrl,
      'xml_url_new': instance.xmlUrlNew,
      'author_script': instance.authorScript,
      'composer_script': instance.composerScript,
      'author': instance.author,
      'composer': instance.composer,
      'style': instance.style,
    };
