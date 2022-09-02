// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'singer_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SingerDetailResponse _$SingerDetailResponseFromJson(
        Map<String, dynamic> json) =>
    SingerDetailResponse(
      data: json['data'] == null
          ? _defaultData
          : SingerDetailResponseData.fromJson(
              json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SingerDetailResponseToJson(
        SingerDetailResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

SingerDetailResponseData _$SingerDetailResponseDataFromJson(
        Map<String, dynamic> json) =>
    SingerDetailResponseData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      nameNew: json['name_new'] as String? ?? '- Not set -',
      images: json['images'] == null
          ? _defaultImagesData
          : SingerDetailResponseDataImages.fromJson(
              json['images'] as Map<String, dynamic>),
      blurHash: json['blur_hash'] == null
          ? _defaultBlurHashData
          : SingerDetailResponseDataBlurHash.fromJson(
              json['blur_hash'] as Map<String, dynamic>),
      songs: (json['songs'] as List<dynamic>?)
              ?.map((e) => SingerDetailResponseDataSongs.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
      songsCount: json['songs_count'] as int? ?? 0,
    );

Map<String, dynamic> _$SingerDetailResponseDataToJson(
        SingerDetailResponseData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'images': instance.images,
      'blur_hash': instance.blurHash,
      'name': instance.name,
      'name_new': instance.nameNew,
      'songs_count': instance.songsCount,
      'songs': instance.songs,
    };

SingerDetailResponseDataImages _$SingerDetailResponseDataImagesFromJson(
        Map<String, dynamic> json) =>
    SingerDetailResponseDataImages(
      small: json['small'] as String? ?? _defaultImgUrl,
      big: json['big'] as String? ?? _defaultImgUrl,
    );

Map<String, dynamic> _$SingerDetailResponseDataImagesToJson(
        SingerDetailResponseDataImages instance) =>
    <String, dynamic>{
      'small': instance.small,
      'big': instance.big,
    };

SingerDetailResponseDataBlurHash _$SingerDetailResponseDataBlurHashFromJson(
        Map<String, dynamic> json) =>
    SingerDetailResponseDataBlurHash(
      small: json['small'] as String? ?? _defaultBlurHash,
      big: json['big'] as String? ?? _defaultBlurHash,
    );

Map<String, dynamic> _$SingerDetailResponseDataBlurHashToJson(
        SingerDetailResponseDataBlurHash instance) =>
    <String, dynamic>{
      'small': instance.small,
      'big': instance.big,
    };

SingerDetailResponseDataSongs _$SingerDetailResponseDataSongsFromJson(
        Map<String, dynamic> json) =>
    SingerDetailResponseDataSongs(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '- Not set -',
      nameScript: json['name_script'] as String? ?? '- Not set -',
      viewCount: json['view_count'] as int? ?? 0,
    );

Map<String, dynamic> _$SingerDetailResponseDataSongsToJson(
        SingerDetailResponseDataSongs instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_script': instance.nameScript,
      'view_count': instance.viewCount,
    };
