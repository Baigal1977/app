class SingerListEntity {
  late List<SingerEntity> data;

  SingerListEntity({required this.data});

  SingerListEntity.empty() {
    data = [];
  }

  SingerListEntity.fromJson(Map<String, dynamic> json) {
    data = <SingerEntity>[];

    if (json['data'] != null) {
      json['data'].forEach((v) {
        data.add(SingerEntity.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['data'] = this.data.map((v) => v.toJson()).toList();
    return data;
  }
}

class SingerEntity {
  late int id;
  late String nameScript;
  late String smallImageUrl;
  late int songsCount;
  late int categoriesCount;

  SingerEntity({
    required this.id,
    required this.nameScript,
    required this.smallImageUrl,
    required this.songsCount,
    required this.categoriesCount,
  });

  SingerEntity.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    nameScript = json['name_script'] ?? '';
    smallImageUrl = json['small_image_url'] ?? '';
    songsCount = json['songs_count'] ?? '';
    categoriesCount = json['categories_count'] ?? '';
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
