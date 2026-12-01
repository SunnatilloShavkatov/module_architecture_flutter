import 'package:home/src/domain/entities/home_category_entity.dart';

class HomeCategoryModel extends HomeCategoryEntity {
  const new({required super.id, required super.name, required super.slug, super.icon});

  factory fromMap(Map<String, dynamic> map) => HomeCategoryModel(
    id: (map['id'] as int?) ?? 0,
    name: (map['name'] as String?) ?? '',
    slug: (map['slug'] as String?) ?? '',
    icon: map['icon'] as String?,
  );

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'slug': slug, 'icon': icon};
}
