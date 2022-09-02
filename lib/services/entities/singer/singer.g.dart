// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'singer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SingerListResponse _$SingerListResponseFromJson(Map<String, dynamic> json) =>
    SingerListResponse(
      data: (json['data'] as List<dynamic>?)
              ?.map((e) =>
                  SingerListResponseData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      links: json['links'] == null
          ? _defaultLinks
          : ResponseLinks.fromJson(json['links'] as Map<String, dynamic>),
      meta: json['meta'] == null
          ? _defaultMeta
          : ResponseMeta.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SingerListResponseToJson(SingerListResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
      'links': instance.links,
      'meta': instance.meta,
    };

SingerListResponseData _$SingerListResponseDataFromJson(
        Map<String, dynamic> json) =>
    SingerListResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      nameScript: json['name_script'] as String? ?? '- Not set -',
      smallImgUrl: json['small_img_url'] as String? ?? _defaultImgUrl,
      smallImgBlurHash:
          json['small_img_blur_hash'] as String? ?? _defaultBlurHash,
      bigImgUrl: json['big_img_url'] as String? ?? _defaultImgUrl,
      bigImgBlurHash: json['big_img_blur_hash'] as String? ?? _defaultBlurHash,
      songsCount: json['songs_count'] as int? ?? 0,
    );

Map<String, dynamic> _$SingerListResponseDataToJson(
        SingerListResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_script': instance.nameScript,
      'small_img_url': instance.smallImgUrl,
      'small_img_blur_hash': instance.smallImgBlurHash,
      'big_img_url': instance.bigImgUrl,
      'big_img_blur_hash': instance.bigImgBlurHash,
      'songs_count': instance.songsCount,
    };
