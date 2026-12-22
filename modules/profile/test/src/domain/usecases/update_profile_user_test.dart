import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';
import 'package:profile/src/domain/repository/profile_repository.dart';
import 'package:profile/src/domain/usecases/update_profile_user.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

void main() {
  late UpdateProfileUser usecase;
  late _MockProfileRepository mockRepository;

  const tUser = ProfileUserEntity(id: 1, email: 'user@test.com', firstName: 'John', lastName: 'Doe', role: 'CLIENT');
  const tParams = UpdateProfileUserParams(
    username: 'johndoe',
    firstName: 'John',
    lastName: 'Doe',
    phone: '+998900000000',
    specialization: 'Barber',
  );

  // Exact values in the stub: swapping any two fields in the usecase makes the test fail.
  When<ResultFuture<ProfileUserEntity>> whenUpdate() => when(
    () => mockRepository.updateProfile(
      username: 'johndoe',
      firstName: 'John',
      lastName: 'Doe',
      phone: '+998900000000',
      specialization: 'Barber',
    ),
  );

  setUp(() {
    mockRepository = _MockProfileRepository();
    usecase = UpdateProfileUser(mockRepository);
  });

  group('UpdateProfileUser', () {
    test('passes every param to the repository and returns the updated user', () async {
      whenUpdate().thenAnswer((_) async => const Right(tUser));

      expect(await usecase(tParams), const Right<Failure, ProfileUserEntity>(tUser));
    });

    test('returns the failure from the repository', () async {
      const failure = ServerFailure(message: 'Phone is taken', statusCode: 409);
      whenUpdate().thenAnswer((_) async => const Left(failure));

      expect(await usecase(tParams), const Left<Failure, ProfileUserEntity>(failure));
    });
  });
}
