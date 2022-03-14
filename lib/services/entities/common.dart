import 'package:json_annotation/json_annotation.dart';

part 'common.g.dart';

const _defaultLinks = ResponseLinks();
const _defaultMeta = ResponseMeta();

@JsonSerializable(genericArgumentFactories: true)
class ListResponse<T> {
  final List<T> data;
  ResponseLinks links;
  ResponseMeta meta;

  ListResponse({
    this.data = const [],
    this.links = _defaultLinks,
    this.meta = _defaultMeta,
  });

  factory ListResponse.fromJson(Map<String, dynamic> json) => _$ListResponseFromJson<T>(json, (e) => e as T);

  Map<String, dynamic> toJson() => _$ListResponseToJson(this, (e) => e as T);
}

@JsonSerializable()
class ResponseMeta {
  final int currentPage;
  final int from;
  final int lastPage;
  final List<ResponseMetaLink> links;
  final String path;
  final int perPage;
  final int to;
  final int total;

  const ResponseMeta({
    this.currentPage = 1,
    this.from = 0,
    this.lastPage = 1,
    this.links = const [],
    this.path = '',
    this.perPage = 15,
    this.to = 0,
    this.total = 0,
  });

  factory ResponseMeta.fromJson(Map<String, dynamic> json) => _$ResponseMetaFromJson(json);

  Map<String, dynamic> toJson() => _$ResponseMetaToJson(this);
}

@JsonSerializable()
class ResponseMetaLink {
  final String url;
  final String label;
  final bool active;

  const ResponseMetaLink({
    this.url = '',
    this.label = '',
    this.active = false,
  });

  factory ResponseMetaLink.fromJson(Map<String, dynamic> json) => _$ResponseMetaLinkFromJson(json);

  Map<String, dynamic> toJson() => _$ResponseMetaLinkToJson(this);
}

@JsonSerializable()
class ResponseLinks {
  final String first;
  final String last;
  final String prev;
  final String next;

  const ResponseLinks({
    this.first = '',
    this.last = '',
    this.prev = '',
    this.next = '',
  });

  factory ResponseLinks.fromJson(Map<String, dynamic> json) => _$ResponseLinksFromJson(json);

  Map<String, dynamic> toJson() => _$ResponseLinksToJson(this);
}
