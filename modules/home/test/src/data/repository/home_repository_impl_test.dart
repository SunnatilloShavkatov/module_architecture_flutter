import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/datasource/home_local_data_source.dart';
import 'package:home/src/data/datasource/home_remote_data_source.dart';
import 'package:home/src/data/models/home_appointment_model.dart';
import 'package:home/src/data/models/home_business_model.dart';
import 'package:home/src/data/models/home_category_model.dart';
import 'package:home/src/data/repository/home_repository_impl.dart';
import 'package:home/src/domain/entities/home_appointment_entity.dart';
import 'package:home/src/domain/entities/home_business_entity.dart';
import 'package:home/src/domain/entities/home_category_entity.dart';
import 'package:home/src/domain/repository/home_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockHomeRemoteDataSource extends Mock implements HomeRemoteDataSource;

class _MockHomeLocalDataSource extends Mock implements HomeLocalDataSource;

void main() {
  late HomeRepository repository;
  late _MockHomeRemoteDataSource mockRemote;

  const tServerException = ServerException(message: 'Unavailable', statusCode: 503);
  const tServerFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
  final tException = Exception('Unexpected');
  final tExceptionFailure = ServerFailure(message: tException.toString());

  setUp(() {
    mockRemote = _MockHomeRemoteDataSource();
    repository = HomeRepositoryImpl(mockRemote, _MockHomeLocalDataSource());
  });

  group('HomeRepositoryImpl.getCategories', () {
    test('returns Right on success', () async {
      const tCategories = [HomeCategoryModel(id: 1, name: 'Spa', slug: 'spa')];
      when(() => mockRemote.getCategories()).thenAnswer((_) async => tCategories);

      final result = await repository.getCategories();

      expect(result, const Right<Failure, List<HomeCategoryEntity>>(tCategories));
    });

    test('returns Left with the server failure on ServerException', () async {
      when(() => mockRemote.getCategories()).thenThrow(tServerException);

      final result = await repository.getCategories();

      expect(result, const Left<Failure, List<HomeCategoryEntity>>(tServerFailure));
    });

    test('returns Left on any other exception', () async {
      when(() => mockRemote.getCategories()).thenThrow(tException);

      final result = await repository.getCategories();

      expect(result, Left<Failure, List<HomeCategoryEntity>>(tExceptionFailure));
    });
  });

  group('HomeRepositoryImpl.getBusinesses', () {
    test('returns Right on success', () async {
      final tBusinesses = [
        HomeBusinessModel.fromMap(const {'id': 1, 'name': 'Test Barber'}),
      ];
      when(() => mockRemote.getBusinesses()).thenAnswer((_) async => tBusinesses);

      final result = await repository.getBusinesses();

      expect(result, Right<Failure, List<HomeBusinessEntity>>(tBusinesses));
    });

    test('returns Left with the server failure on ServerException', () async {
      when(() => mockRemote.getBusinesses()).thenThrow(tServerException);

      final result = await repository.getBusinesses();

      expect(result, const Left<Failure, List<HomeBusinessEntity>>(tServerFailure));
    });

    test('returns Left on any other exception', () async {
      when(() => mockRemote.getBusinesses()).thenThrow(tException);

      final result = await repository.getBusinesses();

      expect(result, Left<Failure, List<HomeBusinessEntity>>(tExceptionFailure));
    });
  });

  group('HomeRepositoryImpl.getMyAppointments', () {
    test('returns Right on success', () async {
      final tAppointments = [
        HomeAppointmentModel.fromMap(const {'id': 1, 'status': 'CONFIRMED'}),
      ];
      when(() => mockRemote.getMyAppointments()).thenAnswer((_) async => tAppointments);

      final result = await repository.getMyAppointments();

      expect(result, Right<Failure, List<HomeAppointmentEntity>>(tAppointments));
    });

    test('returns Left with the server failure on ServerException', () async {
      when(() => mockRemote.getMyAppointments()).thenThrow(tServerException);

      final result = await repository.getMyAppointments();

      expect(result, const Left<Failure, List<HomeAppointmentEntity>>(tServerFailure));
    });

    test('returns Left on any other exception', () async {
      when(() => mockRemote.getMyAppointments()).thenThrow(tException);

      final result = await repository.getMyAppointments();

      expect(result, Left<Failure, List<HomeAppointmentEntity>>(tExceptionFailure));
    });
  });
}
