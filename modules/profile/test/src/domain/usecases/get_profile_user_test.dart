import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';
import 'package:profile/src/domain/repository/profile_repository.dart';
import 'package:profile/src/domain/usecases/get_profile_user.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

void main() {
  late GetProfileUser usecase;
  late _MockProfileRepository mockRepository;

  const tUser = ProfileUserEntity(id: 1, email: 'user@test.com', firstName: 'John', lastName: 'Doe', role: 'CLIENT');

  setUp(() {
    mockRepository = _MockProfileRepository();
    usecase = GetProfileUser(mockRepository);
  });

  group('GetProfileUser', () {
    test('returns the user from the repository', () async {
      when(() => mockRepository.getProfileUser()).thenAnswer((_) async => const Right(tUser));

      expect(await usecase(), const Right<Failure, ProfileUserEntity>(tUser));
      verify(() => mockRepository.getProfileUser()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns the failure from the repository', () async {
      const failure = ServerFailure(message: 'Unavailable', statusCode: 503);
      when(() => mockRepository.getProfileUser()).thenAnswer((_) async => const Left(failure));

      expect(await usecase(), const Left<Failure, ProfileUserEntity>(failure));
    });
  });
}
