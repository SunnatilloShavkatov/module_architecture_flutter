import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/models/home_category_model.dart';
import 'package:home/src/domain/entities/home_category_entity.dart';

void main() {
  group('HomeCategoryModel', () {
    const tMap = {'id': 1, 'name': 'Barbershop', 'slug': 'barbershop', 'icon': 'barber.svg'};
    const tModel = HomeCategoryModel(id: 1, name: 'Barbershop', slug: 'barbershop', icon: 'barber.svg');

    test('is a HomeCategoryEntity', () => expect(tModel, isA<HomeCategoryEntity>()));

    test('fromMap reads every field', () => expect(HomeCategoryModel.fromMap(tMap), tModel));

    test('toMap writes every field', () => expect(tModel.toMap(), tMap));

    test('fromMap falls back to defaults for missing fields', () {
      expect(HomeCategoryModel.fromMap(const {}), const HomeCategoryModel(id: 0, name: '', slug: ''));
    });
  });
}
