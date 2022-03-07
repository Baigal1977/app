import 'package:karaoke/services/entities/common.dart';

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
