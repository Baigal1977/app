class CategoryListEntity {
  late List<CategoryEntity> data;

  CategoryListEntity({required this.data});

  CategoryListEntity.empty() {
    data = [];
  }

  CategoryListEntity.fromJson(Map<String, dynamic> json) {
    data = <CategoryEntity>[];

    if (json['data'] != null) {
      json['data'].forEach((v) {
        data.add(CategoryEntity.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['data'] = this.data.map((v) => v.toJson()).toList();
    return data;
  }
}

class CategoryEntity {
  late int id;
  late String nameScript;

  CategoryEntity({required this.id, required this.nameScript});

  CategoryEntity.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    nameScript = json['name_script'] ?? '-';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name_script'] = nameScript;
    return data;
  }
}
