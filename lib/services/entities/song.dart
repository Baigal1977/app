class SongListEntity {
  List<SongEntity>? data;
  Links? links;
  Meta? meta;

  SongListEntity({this.data, this.links, this.meta});

  SongListEntity.empty() {
    data = [];
  }

  SongListEntity.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <SongEntity>[];
      json['data'].forEach((v) {
        data!.add(SongEntity.fromJson(v));
      });
    }
    links = json['links'] != null ? Links.fromJson(json['links']) : null;
    meta = json['meta'] != null ? Meta.fromJson(json['meta']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    if (links != null) {
      data['links'] = links!.toJson();
    }
    if (meta != null) {
      data['meta'] = meta!.toJson();
    }
    return data;
  }
}

class SongEntity {
  int? id;
  String? nameScript;
  List<Singers>? singers;
  int? viewCount;

  SongEntity({this.id, this.nameScript, this.singers, this.viewCount});

  SongEntity.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameScript = json['name_script'];
    viewCount = json['view_count'];
    if (json['singers'] != null) {
      singers = <Singers>[];
      json['singers'].forEach((v) {
        singers!.add(Singers.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name_script'] = nameScript;
    data['view_count'] = viewCount;
    if (singers != null) {
      data['singers'] = singers!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Singers {
  int? id;
  String? nameScript;
  String? smallImageUrl;
  int? songsCount;
  int? categoriesCount;

  Singers({this.id, this.nameScript, this.smallImageUrl, this.songsCount, this.categoriesCount});

  Singers.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameScript = json['name_script'];
    smallImageUrl = json['small_image_url'];
    songsCount = json['songs_count'];
    categoriesCount = json['categories_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name_script'] = nameScript;
    data['small_image_url'] = smallImageUrl;
    data['songs_count'] = songsCount;
    data['categories_count'] = categoriesCount;
    return data;
  }
}

class Links {
  String? first;
  String? last;
  String? prev;
  String? next;

  Links({this.first, this.last, this.prev, this.next});

  Links.fromJson(Map<String, dynamic> json) {
    first = json['first'];
    last = json['last'];
    prev = json['prev'];
    next = json['next'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['first'] = this.first;
    data['last'] = this.last;
    data['prev'] = this.prev;
    data['next'] = this.next;
    return data;
  }
}

class Meta {
  int? currentPage;
  int? from;
  int? lastPage;
  List<MetaLink>? links;
  String? path;
  int? perPage;
  int? to;
  int? total;

  Meta({this.currentPage, this.from, this.lastPage, this.links, this.path, this.perPage, this.to, this.total});

  Meta.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    from = json['from'];
    lastPage = json['last_page'];

    if (json['links'] != null) {
      links = <MetaLink>[];
      json['links'].forEach((v) {
        links!.add(MetaLink.fromJson(v));
      });
    }

    path = json['path'];
    perPage = json['per_page'];
    to = json['to'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['current_page'] = currentPage;
    data['from'] = from;
    data['last_page'] = lastPage;
    if (links != null) {
      data['links'] = links!.map((v) => v.toJson()).toList();
    }
    data['path'] = path;
    data['per_page'] = perPage;
    data['to'] = to;
    data['total'] = total;
    return data;
  }
}

class MetaLink {
  String? url;
  String? label;
  bool? active;

  MetaLink({this.url, this.label, this.active});

  MetaLink.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    label = json['label'];
    active = json['active'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['label'] = label;
    data['active'] = active;
    return data;
  }
}
