import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/domain/entities/home_business_entity.dart';
import 'package:home/src/domain/repository/home_repository.dart';
import 'package:home/src/domain/usecases/get_home_businesses.dart';
import 'package:mocktail/mocktail.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

void main() {
  late GetHomeBusinesses usecase;
  late _MockHomeRepository mockRepository;

  setUp(() {
    mockRepository = _MockHomeRepository();
    usecase = GetHomeBusinesses(mockRepository);
  });

  group('GetHomeBusinesses', () {
    test('returns the list from the repository', () async {
      const tList = [
        HomeBusinessEntity(
          id: '1',
          name: 'Test Barber',
          rating: 4.5,
          reviewCount: 10,
          imageUrl: '',
          distance: '1 km',
          waitTime: '10 min',
          isOpen: true,
          description: '',
          workingHours: '9:00 - 18:00',
          phoneNumber: '',
          address: '',
        ),
      ];
      when(() => mockRepository.getBusinesses()).thenAnswer((_) async => const Right(tList));

      final result = await usecase();

      expect(result, const Right<Failure, List<HomeBusinessEntity>>(tList));
      verify(() => mockRepository.getBusinesses()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns the failure from the repository', () async {
      const tFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
      when(() => mockRepository.getBusinesses()).thenAnswer((_) async => const Left(tFailure));

      final result = await usecase();

      expect(result, const Left<Failure, List<HomeBusinessEntity>>(tFailure));
    });
  });
}
