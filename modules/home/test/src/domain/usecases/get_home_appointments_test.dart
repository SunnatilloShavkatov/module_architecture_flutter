import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/domain/entities/home_appointment_entity.dart';
import 'package:home/src/domain/repository/home_repository.dart';
import 'package:home/src/domain/usecases/get_home_appointments.dart';
import 'package:mocktail/mocktail.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

void main() {
  late GetHomeAppointments usecase;
  late _MockHomeRepository mockRepository;

  setUp(() {
    mockRepository = _MockHomeRepository();
    usecase = GetHomeAppointments(mockRepository);
  });

  group('GetHomeAppointments', () {
    test('returns the list from the repository', () async {
      final tList = [
        HomeAppointmentEntity(
          id: 1,
          userId: 10,
          businessId: 20,
          staffId: 30,
          services: const [],
          startTime: DateTime(2024, 6, 15, 10),
          endTime: DateTime(2024, 6, 15, 11),
          status: 'CONFIRMED',
          totalPrice: 50,
        ),
      ];
      when(() => mockRepository.getMyAppointments()).thenAnswer((_) async => Right(tList));

      final result = await usecase();

      expect(result, Right<Failure, List<HomeAppointmentEntity>>(tList));
      verify(() => mockRepository.getMyAppointments()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns the failure from the repository', () async {
      const tFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
      when(() => mockRepository.getMyAppointments()).thenAnswer((_) async => const Left(tFailure));

      final result = await usecase();

      expect(result, const Left<Failure, List<HomeAppointmentEntity>>(tFailure));
    });
  });
}
