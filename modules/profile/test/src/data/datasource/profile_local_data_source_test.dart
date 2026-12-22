import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/data/datasource/profile_local_data_source_impl.dart';
import 'package:profile/src/data/models/profile_user_model.dart';

class _MockLocalSource extends Mock implements LocalSource;

void main() {
  late ProfileLocalDataSource dataSource;
  late _MockLocalSource mockLocalSource;

  const tUser = ProfileUserModel(
    id: 1,
    email: 'user@test.com',
    firstName: 'John',
    lastName: 'Doe',
    role: 'MASTER',
    phone: '+998900000000',
  );

  void stubStored({Object? userData, String firstName = '', String phone = '', int userId = 0}) {
    when(() => mockLocalSource.getValue<dynamic>(key: StorageKeys.userData)).thenReturn(userData);
    when(() => mockLocalSource.firstName).thenReturn(firstName);
    when(() => mockLocalSource.phone).thenReturn(phone);
    when(() => mockLocalSource.userId).thenReturn(userId);
  }

  setUp(() {
    mockLocalSource = _MockLocalSource();
    dataSource = ProfileLocalDataSourceImpl(mockLocalSource);
  });

  group('getProfileUser', () {
    test('returns the stored user', () {
      // Hive returns maps as Map<dynamic, dynamic>.
      stubStored(userData: Map<dynamic, dynamic>.from(tUser.toMap()));

      expect(dataSource.getProfileUser(), tUser);
    });

    for (final (field, firstName, phone, userId) in const [
      ('first name', 'John', '', 0),
      ('phone', '', '+998900000000', 0),
      ('user id', '', '', 1),
    ]) {
      test('builds a user from login data when only the $field is stored', () {
        stubStored(firstName: firstName, phone: phone, userId: userId);

        expect(
          dataSource.getProfileUser(),
          ProfileUserModel(id: userId, email: '', firstName: firstName, lastName: '', role: 'CLIENT', phone: phone),
        );
      });
    }

    test('returns null when nothing is stored', () {
      stubStored(firstName: ' ', phone: ' ');

      expect(dataSource.getProfileUser(), isNull);
    });
  });

  group('saveProfileUser', () {
    setUp(() {
      when(() => mockLocalSource.setUserId(any())).thenAnswer((_) async {});
      when(() => mockLocalSource.setFirstName(any())).thenAnswer((_) async {});
      when(() => mockLocalSource.setPhone(any())).thenAnswer((_) async {});
      when(
        () => mockLocalSource.setValue<Map<String, dynamic>>(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockLocalSource.setValue<String>(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});
    });

    test('stores every field', () async {
      await dataSource.saveProfileUser(tUser);

      verify(() => mockLocalSource.setUserId(1)).called(1);
      verify(() => mockLocalSource.setFirstName('John')).called(1);
      verify(() => mockLocalSource.setPhone('+998900000000')).called(1);
      verify(() => mockLocalSource.setValue<Map<String, dynamic>>(key: StorageKeys.userData, value: tUser.toMap()))
          .called(1);
      verify(() => mockLocalSource.setValue<String>(key: StorageKeys.lastname, value: 'Doe')).called(1);
      verify(() => mockLocalSource.setValue<String>(key: StorageKeys.email, value: 'user@test.com')).called(1);
      verify(() => mockLocalSource.setValue<String>(key: StorageKeys.role, value: 'MASTER')).called(1);
    });

    test('stores an empty phone when the user has none', () async {
      await dataSource.saveProfileUser(ProfileUserModel.fromMap(const {'userId': 1}));

      verify(() => mockLocalSource.setPhone('')).called(1);
    });
  });
}
