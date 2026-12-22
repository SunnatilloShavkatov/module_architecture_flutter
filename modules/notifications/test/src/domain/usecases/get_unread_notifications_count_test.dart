import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notifications/src/domain/repository/notifications_repository.dart';
import 'package:notifications/src/domain/usecases/get_unread_notifications_count.dart';

class _MockNotificationsRepository extends Mock implements NotificationsRepository;

void main() {
  late GetUnreadNotificationsCount usecase;
  late _MockNotificationsRepository mockRepository;

  setUp(() {
    mockRepository = _MockNotificationsRepository();
    usecase = GetUnreadNotificationsCount(mockRepository);
  });

  test('returns the count from the repository on success', () async {
    when(() => mockRepository.getUnreadCount()).thenAnswer((_) async => const Right(4));

    final result = await usecase();

    expect(result, const Right<Failure, int>(4));
    verify(() => mockRepository.getUnreadCount()).called(1);
  });

  test('returns the repository failure', () async {
    const failure = ServerFailure(message: 'Unavailable', statusCode: 500);
    when(() => mockRepository.getUnreadCount()).thenAnswer((_) async => const Left(failure));

    final result = await usecase();

    expect(result, const Left<Failure, int>(failure));
  });
}
