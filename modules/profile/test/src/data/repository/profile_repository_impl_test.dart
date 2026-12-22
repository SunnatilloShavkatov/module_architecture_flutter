import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/data/datasource/profile_local_data_source_impl.dart';
import 'package:profile/src/data/datasource/profile_remote_data_source.dart';
import 'package:profile/src/data/models/profile_user_model.dart';
import 'package:profile/src/data/repository/profile_repository_impl.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';
import 'package:profile/src/domain/repository/profile_repository.dart';

class _MockRemoteDataSource extends Mock implements ProfileRemoteDataSource;

class _MockLocalDataSource extends Mock implements ProfileLocalDataSource;

void main() {
  late ProfileRepository repository;
  late _MockRemoteDataSource mockRemoteDataSource;
  late _MockLocalDataSource mockLocalDataSource;

  const tCached = ProfileUserModel(id: 1, email: '', firstName: 'Cached', lastName: '', role: 'CLIENT');
  const tRemote = ProfileUserModel(id: 1, email: 'user@test.com', firstName: 'John', lastName: 'Doe', role: 'CLIENT');
  const tException = ServerException(message: 'Unavailable', statusCode: 503);

  setUpAll(() => registerFallbackValue(tRemote));

  setUp(() {
    mockRemoteDataSource = _MockRemoteDataSource();
    mockLocalDataSource = _MockLocalDataSource();
    repository = ProfileRepositoryImpl(mockRemoteDataSource, mockLocalDataSource);
    when(() => mockLocalDataSource.saveProfileUser(any())).thenAnswer((_) async {});
  });

  group('getProfileUser', () {
    test('returns the remote user and caches it', () async {
      when(() => mockLocalDataSource.getProfileUser()).thenReturn(tCached);
      when(() => mockRemoteDataSource.getProfileUser()).thenAnswer((_) async => tRemote);

      expect(await repository.getProfileUser(), const Right<Failure, ProfileUserEntity>(tRemote));
      verify(() => mockLocalDataSource.saveProfileUser(tRemote)).called(1);
    });

    test('returns the remote user when reading the cache fails', () async {
      when(() => mockLocalDataSource.getProfileUser()).thenThrow(StateError('Broken cache'));
      when(() => mockRemoteDataSource.getProfileUser()).thenAnswer((_) async => tRemote);

      expect(await repository.getProfileUser(), const Right<Failure, ProfileUserEntity>(tRemote));
    });

    for (final error in [tException, Exception('No connection')]) {
      test('returns the cached user when the request fails with ${error.runtimeType}', () async {
        when(() => mockLocalDataSource.getProfileUser()).thenReturn(tCached);
        when(() => mockRemoteDataSource.getProfileUser()).thenThrow(error);

        expect(await repository.getProfileUser(), const Right<Failure, ProfileUserEntity>(tCached));
        verifyNever(() => mockLocalDataSource.saveProfileUser(any()));
      });
    }

    test('returns ServerFailure when the request fails and there is no cache', () async {
      when(() => mockLocalDataSource.getProfileUser()).thenReturn(null);
      when(() => mockRemoteDataSource.getProfileUser()).thenThrow(tException);

      expect(await repository.getProfileUser(), Left<Failure, ProfileUserEntity>(tException.failure));
    });

    test('returns ServerFailure for any other exception when there is no cache', () async {
      when(() => mockLocalDataSource.getProfileUser()).thenReturn(null);
      when(() => mockRemoteDataSource.getProfileUser()).thenThrow(Exception('No connection'));

      expect(
        await repository.getProfileUser(),
        const Left<Failure, ProfileUserEntity>(ServerFailure(message: 'Exception: No connection')),
      );
    });
  });

  group('updateProfile', () {
    When<Future<ProfileUserModel>> whenUpdate() => when(
      () => mockRemoteDataSource.updateProfile(
        username: 'johndoe',
        firstName: 'John',
        lastName: 'Doe',
        phone: '+998900000000',
        specialization: 'Barber',
      ),
    );

    ResultFuture<ProfileUserEntity> updateProfile() => repository.updateProfile(
      username: 'johndoe',
      firstName: 'John',
      lastName: 'Doe',
      phone: '+998900000000',
      specialization: 'Barber',
    );

    test('returns the updated user and caches it', () async {
      whenUpdate().thenAnswer((_) async => tRemote);

      expect(await updateProfile(), const Right<Failure, ProfileUserEntity>(tRemote));
      verify(() => mockLocalDataSource.saveProfileUser(tRemote)).called(1);
    });

    test('returns ServerFailure and keeps the cache when the server rejects the update', () async {
      whenUpdate().thenThrow(tException);

      expect(await updateProfile(), Left<Failure, ProfileUserEntity>(tException.failure));
      verifyNever(() => mockLocalDataSource.saveProfileUser(any()));
    });

    test('returns ServerFailure for any other exception', () async {
      whenUpdate().thenThrow(Exception('No connection'));

      expect(
        await updateProfile(),
        const Left<Failure, ProfileUserEntity>(ServerFailure(message: 'Exception: No connection')),
      );
    });
  });
}
