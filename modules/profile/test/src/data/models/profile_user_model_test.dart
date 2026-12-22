import 'package:flutter_test/flutter_test.dart';
import 'package:profile/src/data/models/profile_user_model.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';

void main() {
  const tModel = ProfileUserModel(
    id: 1,
    email: 'user@test.com',
    firstName: 'John',
    lastName: 'Doe',
    role: 'MASTER',
    phone: '+998900000000',
    username: 'johndoe',
    specialization: 'Barber',
  );
  const Map<String, dynamic> tMap = {
    'userId': 1,
    'email': 'user@test.com',
    'firstName': 'John',
    'lastName': 'Doe',
    'role': 'MASTER',
    'phone': '+998900000000',
    'username': 'johndoe',
    'specialization': 'Barber',
  };

  group('ProfileUserModel', () {
    test('is a ProfileUserEntity', () {
      expect(tModel, isA<ProfileUserEntity>());
    });

    test('fromMap reads every field', () {
      expect(ProfileUserModel.fromMap(tMap), tModel);
    });

    test('toMap writes every field', () {
      expect(tModel.toMap(), tMap);
    });

    test('fromMap falls back to id when userId is missing', () {
      expect(ProfileUserModel.fromMap(const {'id': 5}).id, 5);
    });

    test('fromMap prefers userId over id', () {
      expect(ProfileUserModel.fromMap(const {'userId': 1, 'id': 5}).id, 1);
    });

    test('fromMap uses defaults when the map is empty', () {
      expect(
        ProfileUserModel.fromMap(const {}),
        const ProfileUserModel(id: 0, email: '', firstName: '', lastName: '', role: 'CLIENT'),
      );
    });

    test('fromMap throws TypeError when a field has a wrong type', () {
      expect(() => ProfileUserModel.fromMap(const {'userId': '1'}), throwsA(isA<TypeError>()));
    });
  });
}
