import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/domain/entities/home_category_entity.dart';
import 'package:home/src/domain/repository/home_repository.dart';
import 'package:home/src/domain/usecases/get_home_categories.dart';
import 'package:mocktail/mocktail.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

void main() {
  late GetHomeCategories usecase;
  late _MockHomeRepository mockRepository;

  setUp(() {
    mockRepository = _MockHomeRepository();
    usecase = GetHomeCategories(mockRepository);
  });

  group('GetHomeCategories', () {
    test('returns the list from the repository', () async {
      const tList = [HomeCategoryEntity(id: 1, name: 'Spa', slug: 'spa')];
      when(() => mockRepository.getCategories()).thenAnswer((_) async => const Right(tList));

      final result = await usecase();

      expect(result, const Right<Failure, List<HomeCategoryEntity>>(tList));
      verify(() => mockRepository.getCategories()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns the failure from the repository', () async {
      const tFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
      when(() => mockRepository.getCategories()).thenAnswer((_) async => const Left(tFailure));

      final result = await usecase();

      expect(result, const Left<Failure, List<HomeCategoryEntity>>(tFailure));
    });
  });
}
