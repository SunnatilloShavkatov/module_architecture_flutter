import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notifications/src/data/datasource/notifications_remote_data_source.dart';
import 'package:notifications/src/data/models/notification_model.dart';
import 'package:notifications/src/data/repository/notifications_repository_impl.dart';
import 'package:notifications/src/domain/entities/notification_entity.dart';

class _MockRemoteDataSource extends Mock implements NotificationsRemoteDataSource;

void main() {
  late NotificationsRepositoryImpl repository;
  late _MockRemoteDataSource mockRemoteDataSource;

  final tModel = NotificationModel(
    id: '1',
    title: 'Title',
    message: 'Message',
    timestamp: DateTime(2024, 6, 15),
    isRead: false,
    type: 'general',
  );

  setUp(() {
    mockRemoteDataSource = _MockRemoteDataSource();
    repository = NotificationsRepositoryImpl(mockRemoteDataSource);
  });

  test('getNotifications returns Right(List<NotificationEntity>) on remote success', () async {
    when(() => mockRemoteDataSource.getNotifications(page: 1)).thenAnswer((_) async => [tModel]);

    final result = await repository.getNotifications(page: 1);

    expect(result.isRight, isTrue);
    result.fold((_) => fail('Should not fail'), (data) => expect(data.length, 1));
  });

  test('getNotifications returns an empty list when there are no notifications', () async {
    when(() => mockRemoteDataSource.getNotifications(page: 1)).thenAnswer((_) async => []);

    final result = await repository.getNotifications(page: 1);

    expect(result.isRight, isTrue);
    result.fold((_) => fail('Should not fail'), (data) => expect(data, isEmpty));
  });

  test('markAsRead returns Right(unit) on remote success', () async {
    when(() => mockRemoteDataSource.markAsRead(id: '1')).thenAnswer((_) async {});

    final result = await repository.markAsRead(id: '1');

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('clearAll returns Right(unit) on remote success', () async {
    when(() => mockRemoteDataSource.clearAll()).thenAnswer((_) async {});

    final result = await repository.clearAll();

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('getUnreadCount returns Right(int) on remote success', () async {
    when(() => mockRemoteDataSource.getUnreadCount()).thenAnswer((_) async => 3);

    final result = await repository.getUnreadCount();

    expect(result, const Right<Failure, int>(3));
  });

  group('when the remote data source fails', () {
    const tException = ServerException(message: 'Unavailable', statusCode: 503);
    const tFailure = ServerFailure(message: 'Unavailable', statusCode: 503);

    test('getNotifications returns the failure on every page', () async {
      when(() => mockRemoteDataSource.getNotifications(page: any(named: 'page'))).thenThrow(tException);

      for (final page in [1, 2]) {
        final result = await repository.getNotifications(page: page);

        expect(result, const Left<Failure, List<NotificationEntity>>(tFailure));
      }
    });

    test('markAsRead returns the failure', () async {
      when(() => mockRemoteDataSource.markAsRead(id: '1')).thenThrow(tException);

      expect(await repository.markAsRead(id: '1'), const Left<Failure, Unit>(tFailure));
    });

    test('clearAll returns the failure', () async {
      when(() => mockRemoteDataSource.clearAll()).thenThrow(tException);

      expect(await repository.clearAll(), const Left<Failure, Unit>(tFailure));
    });

    test('getUnreadCount returns the failure', () async {
      when(() => mockRemoteDataSource.getUnreadCount()).thenThrow(tException);

      expect(await repository.getUnreadCount(), const Left<Failure, int>(tFailure));
    });

    test('any other exception becomes a ServerFailure', () async {
      when(() => mockRemoteDataSource.getUnreadCount()).thenThrow(Exception('boom'));

      final result = await repository.getUnreadCount();

      expect(result, const Left<Failure, int>(ServerFailure(message: 'Exception: boom')));
    });
  });
}
