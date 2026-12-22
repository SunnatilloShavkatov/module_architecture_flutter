import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/models/home_business_model.dart';
import 'package:home/src/domain/entities/home_business_entity.dart';

void main() {
  group('HomeBusinessModel', () {
    const tMap = {
      'id': '7',
      'name': 'Test Barber',
      'rating': 4.5,
      'reviewCount': 10,
      'imageUrl': 'https://example.com/img.jpg',
      'distance': '1 km',
      'waitTime': '10 min',
      'isOpen': true,
      'description': 'A test barber',
      'workingHours': '9:00 - 18:00',
      'phoneNumber': '+1234567890',
      'address': '123 Main St',
    };
    const tModel = HomeBusinessModel(
      id: '7',
      name: 'Test Barber',
      rating: 4.5,
      reviewCount: 10,
      imageUrl: 'https://example.com/img.jpg',
      distance: '1 km',
      waitTime: '10 min',
      isOpen: true,
      description: 'A test barber',
      workingHours: '9:00 - 18:00',
      phoneNumber: '+1234567890',
      address: '123 Main St',
    );

    test('is a HomeBusinessEntity', () => expect(tModel, isA<HomeBusinessEntity>()));

    test('fromMap reads every field', () => expect(HomeBusinessModel.fromMap(tMap), tModel));

    test('toMap writes every field', () => expect(tModel.toMap(), tMap));

    test('fromMap converts a numeric id and an integer rating', () {
      final model = HomeBusinessModel.fromMap(const {'id': 7, 'rating': 4});

      expect(model.id, '7');
      expect(model.rating, 4.0);
    });

    test('fromMap falls back to defaults for missing fields', () {
      expect(
        HomeBusinessModel.fromMap(const {}),
        const HomeBusinessModel(
          id: '',
          name: '',
          rating: 0,
          reviewCount: 0,
          imageUrl: '',
          distance: 'N/A',
          waitTime: 'Unknown',
          isOpen: false,
          description: '',
          workingHours: '9AM - 8PM',
          phoneNumber: '',
          address: '',
        ),
      );
    });

    test('fromMap ignores a rating that is not a number', () {
      expect(HomeBusinessModel.fromMap(const {'rating': 'high'}).rating, 0);
    });
  });
}
