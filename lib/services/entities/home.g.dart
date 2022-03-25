// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeResponse _$HomeResponseFromJson(Map<String, dynamic> json) => HomeResponse(
      name: json['name'] as String? ?? 'GerKaraoke',
      sliders: (json['sliders'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      songs: json['songs'] == null
          ? const HomeSongs()
          : HomeSongs.fromJson(json['songs'] as Map<String, dynamic>),
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => HomeSinger.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$HomeResponseToJson(HomeResponse instance) =>
    <String, dynamic>{
      'name': instance.name,
      'sliders': instance.sliders,
      'songs': instance.songs,
      'singers': instance.singers,
    };

HomeSinger _$HomeSingerFromJson(Map<String, dynamic> json) => HomeSinger(
      id: json['id'] as int? ?? 0,
      nameScript: json['name_script'] as String? ?? '',
      smallImageUrl: json['small_img_url'] as String? ?? _defaultImgUrl,
      smallImageBlurHash:
          json['small_img_blur_hash'] as String? ?? _defaultBlurHash,
      songsCount: json['songs_count'] as int? ?? 0,
    );

Map<String, dynamic> _$HomeSingerToJson(HomeSinger instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name_script': instance.nameScript,
      'small_img_url': instance.smallImageUrl,
      'small_img_blur_hash': instance.smallImageBlurHash,
      'songs_count': instance.songsCount,
    };

HomeSongs _$HomeSongsFromJson(Map<String, dynamic> json) => HomeSongs(
      latest: (json['latest'] as List<dynamic>?)
              ?.map((e) => HomeSong.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      popular: (json['popular'] as List<dynamic>?)
              ?.map((e) => HomeSong.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$HomeSongsToJson(HomeSongs instance) => <String, dynamic>{
      'latest': instance.latest,
      'popular': instance.popular,
    };

HomeSong _$HomeSongFromJson(Map<String, dynamic> json) => HomeSong(
      id: json['id'] as int? ?? 0,
      nameScript: json['name_script'] as String? ?? '',
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => HomeSinger.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      viewCount: json['view_count'] as int? ?? 0,
    );

Map<String, dynamic> _$HomeSongToJson(HomeSong instance) => <String, dynamic>{
      'id': instance.id,
      'name_script': instance.nameScript,
      'singers': instance.singers,
      'view_count': instance.viewCount,
    };
