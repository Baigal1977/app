import 'package:karaoke/services/entities/common.dart';

class SingerListEntity {
  List<SingerListEntityData>? data;
  Links? links;
  Meta? meta;

  SingerListEntity({this.data, this.links, this.meta});

  SingerListEntity.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <SingerListEntityData>[];
      json['data'].forEach((v) {
        data!.add(SingerListEntityData.fromJson(v));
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

class SingerListEntityData {
  int? id;
  String? nameScript;
  String? smallImageUrl;
  int? songsCount;
  int? categoriesCount;

  SingerListEntityData({this.id, this.nameScript, this.smallImageUrl, this.songsCount, this.categoriesCount});

  SingerListEntityData.fromJson(Map<String, dynamic> json) {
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
