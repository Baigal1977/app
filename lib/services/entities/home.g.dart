// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_HomeResponse _$$_HomeResponseFromJson(Map<String, dynamic> json) =>
    _$_HomeResponse(
      name: json['name'] as String? ?? 'GerKaraoke',
      sliders: (json['sliders'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      songs: Songs.fromJson(json['songs'] as Map<String, dynamic>),
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => Singer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$_HomeResponseToJson(_$_HomeResponse instance) =>
    <String, dynamic>{
      'name': instance.name,
      'sliders': instance.sliders,
      'songs': instance.songs,
      'singers': instance.singers,
    };

_$_Singer _$$_SingerFromJson(Map<String, dynamic> json) => _$_Singer(
      id: json['id'] as int? ?? 0,
      nameScript: json['name_script'] as String? ?? '',
      smallImageUrl: json['small_image_url'] as String? ?? _defaultImgUrl,
      songsCount: json['songs_count'] as int? ?? 0,
      categoriesCount: json['categories_count'] as int? ?? 0,
    );

Map<String, dynamic> _$$_SingerToJson(_$_Singer instance) => <String, dynamic>{
      'id': instance.id,
      'name_script': instance.nameScript,
      'small_image_url': instance.smallImageUrl,
      'songs_count': instance.songsCount,
      'categories_count': instance.categoriesCount,
    };

_$_Songs _$$_SongsFromJson(Map<String, dynamic> json) => _$_Songs(
      latest: (json['latest'] as List<dynamic>?)
              ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      popular: (json['popular'] as List<dynamic>?)
              ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$_SongsToJson(_$_Songs instance) => <String, dynamic>{
      'latest': instance.latest,
      'popular': instance.popular,
    };

_$_Song _$$_SongFromJson(Map<String, dynamic> json) => _$_Song(
      id: json['id'] as int? ?? 0,
      nameScript: json['name_script'] as String? ?? '',
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => Singer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      viewCount: json['view_count'] as int? ?? 0,
    );

Map<String, dynamic> _$$_SongToJson(_$_Song instance) => <String, dynamic>{
      'id': instance.id,
      'name_script': instance.nameScript,
      'singers': instance.singers,
      'view_count': instance.viewCount,
    };
