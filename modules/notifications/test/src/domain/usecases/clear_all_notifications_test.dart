import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notifications/src/domain/repository/notifications_repository.dart';
import 'package:notifications/src/domain/usecases/clear_all_notifications.dart';

class _MockNotificationsRepository extends Mock implements NotificationsRepository;

void main() {
  late ClearAllNotifications usecase;
  late _MockNotificationsRepository mockRepository;

  setUp(() {
    mockRepository = _MockNotificationsRepository();
    usecase = ClearAllNotifications(mockRepository);
  });

  test('returns Right(unit) from the repository on success', () async {
    when(() => mockRepository.clearAll()).thenAnswer((_) async => const Right(unit));

    final result = await usecase();

    expect(result, const Right<Failure, Unit>(unit));
    verify(() => mockRepository.clearAll()).called(1);
  });

  test('returns the repository failure', () async {
    const failure = ServerFailure(message: 'Unavailable', statusCode: 500);
    when(() => mockRepository.clearAll()).thenAnswer((_) async => const Left(failure));

    final result = await usecase();

    expect(result, const Left<Failure, Unit>(failure));
  });
}
