import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notifications/src/domain/repository/notifications_repository.dart';
import 'package:notifications/src/domain/usecases/mark_notification_as_read.dart';

class _MockNotificationsRepository extends Mock implements NotificationsRepository;

void main() {
  late MarkNotificationAsRead usecase;
  late _MockNotificationsRepository mockRepository;

  setUp(() {
    mockRepository = _MockNotificationsRepository();
    usecase = MarkNotificationAsRead(mockRepository);
  });

  test('passes the id to the repository and returns Right(unit) on success', () async {
    when(() => mockRepository.markAsRead(id: '7')).thenAnswer((_) async => const Right(unit));

    final result = await usecase(const MarkNotificationParams(id: '7'));

    expect(result, const Right<Failure, Unit>(unit));
    verify(() => mockRepository.markAsRead(id: '7')).called(1);
  });

  test('returns the repository failure', () async {
    const failure = ServerFailure(message: 'Not found', statusCode: 404);
    when(() => mockRepository.markAsRead(id: '7')).thenAnswer((_) async => const Left(failure));

    final result = await usecase(const MarkNotificationParams(id: '7'));

    expect(result, const Left<Failure, Unit>(failure));
  });
}
