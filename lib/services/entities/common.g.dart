// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'common.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListResponse<T> _$ListResponseFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    ListResponse<T>(
      data:
          (json['data'] as List<dynamic>?)?.map(fromJsonT).toList() ?? const [],
      links: json['links'] == null
          ? _defaultLinks
          : ResponseLinks.fromJson(json['links'] as Map<String, dynamic>),
      meta: json['meta'] == null
          ? _defaultMeta
          : ResponseMeta.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ListResponseToJson<T>(
  ListResponse<T> instance,
  Object? Function(T value) toJsonT,
) =>
    <String, dynamic>{
      'data': instance.data.map(toJsonT).toList(),
      'links': instance.links,
      'meta': instance.meta,
    };

ResponseMeta _$ResponseMetaFromJson(Map<String, dynamic> json) => ResponseMeta(
      currentPage: json['current_page'] as int? ?? 1,
      from: json['from'] as int? ?? 0,
      lastPage: json['last_page'] as int? ?? 1,
      links: (json['links'] as List<dynamic>?)
              ?.map((e) => ResponseMetaLink.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      path: json['path'] as String? ?? '',
      perPage: json['per_page'] as int? ?? 15,
      to: json['to'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
    );

Map<String, dynamic> _$ResponseMetaToJson(ResponseMeta instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'from': instance.from,
      'last_page': instance.lastPage,
      'links': instance.links,
      'path': instance.path,
      'per_page': instance.perPage,
      'to': instance.to,
      'total': instance.total,
    };

ResponseMetaLink _$ResponseMetaLinkFromJson(Map<String, dynamic> json) =>
    ResponseMetaLink(
      url: json['url'] as String? ?? '',
      label: json['label'] as String? ?? '',
      active: json['active'] as bool? ?? false,
    );

Map<String, dynamic> _$ResponseMetaLinkToJson(ResponseMetaLink instance) =>
    <String, dynamic>{
      'url': instance.url,
      'label': instance.label,
      'active': instance.active,
    };

ResponseLinks _$ResponseLinksFromJson(Map<String, dynamic> json) =>
    ResponseLinks(
      first: json['first'] as String? ?? '',
      last: json['last'] as String? ?? '',
      prev: json['prev'] as String? ?? '',
      next: json['next'] as String? ?? '',
    );

Map<String, dynamic> _$ResponseLinksToJson(ResponseLinks instance) =>
    <String, dynamic>{
      'first': instance.first,
      'last': instance.last,
      'prev': instance.prev,
      'next': instance.next,
    };
