import 'package:flutter_test/flutter_test.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';
import 'package:profile/src/presentation/edit_profile/args/edit_profile_args.dart';

void main() {
  const tArgs = EditProfileArgs(
    user: ProfileUserEntity(
      id: 1,
      email: 'user@test.com',
      firstName: 'John',
      lastName: 'Doe',
      role: 'CLIENT',
      phone: '+998900000000',
      username: 'johndoe',
      specialization: 'Barber',
    ),
  );

  group('EditProfileArgs.parse', () {
    test('returns the typed instance as is', () {
      expect(EditProfileArgs.parse(tArgs), same(tArgs));
    });

    test('restores the args from toMap', () {
      expect(EditProfileArgs.parse(tArgs.toMap()), tArgs);
    });

    test('reads query parameters when extra is null (deep link)', () {
      expect(
        EditProfileArgs.parse(
          null,
          queryParameters: const {
            'id': '1',
            'email': 'user@test.com',
            'firstName': 'John',
            'lastName': 'Doe',
            'role': 'CLIENT',
            'phone': '+998900000000',
            'username': 'johndoe',
            'specialization': 'Barber',
          },
        ),
        tArgs,
      );
    });

    test('prefers extra over query parameters', () {
      final args = EditProfileArgs.parse(
        const {'firstName': 'John'},
        queryParameters: const {'firstName': 'Ignored', 'lastName': 'Doe'},
      );

      expect(args.user.firstName, 'John');
      expect(args.user.lastName, 'Doe');
    });

    test('uses defaults when there is no input', () {
      expect(
        EditProfileArgs.parse(null),
        const EditProfileArgs(
          user: ProfileUserEntity(id: 0, email: '', firstName: '', lastName: '', role: ''),
        ),
      );
    });

    test('uses 0 when the id is not a number', () {
      expect(EditProfileArgs.parse(null, queryParameters: const {'id': 'abc'}).user.id, 0);
    });
  });
}
