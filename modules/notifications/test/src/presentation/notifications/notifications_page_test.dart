import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:notifications/src/domain/entities/notification_entity.dart';
import 'package:notifications/src/domain/usecases/clear_all_notifications.dart';
import 'package:notifications/src/domain/usecases/get_notifications.dart';
import 'package:notifications/src/domain/usecases/mark_notification_as_read.dart';
import 'package:notifications/src/presentation/notifications/bloc/notifications_bloc.dart';
import 'package:notifications/src/router/notifications_router.dart';

import '../../../test_helpers/pump_router.dart';

class _MockInjector extends Mock implements Injector;

class _MockGetNotifications extends Mock implements GetNotifications;

class _MockMarkNotificationAsRead extends Mock implements MarkNotificationAsRead;

class _MockClearAllNotifications extends Mock implements ClearAllNotifications;

void main() {
  late _MockInjector mockInjector;
  late _MockGetNotifications mockGetNotifications;
  late _MockMarkNotificationAsRead mockMarkAsRead;
  late _MockClearAllNotifications mockClearAll;

  NotificationEntity notification(String id, {bool isRead = false}) => NotificationEntity(
    id: id,
    title: 'Title $id',
    message: 'Message $id',
    timestamp: DateTime(2024, 6, 15),
    isRead: isRead,
    type: 'general',
  );

  setUpAll(() {
    registerFallbackValue(const GetNotificationsParams(page: 1));
    registerFallbackValue(const MarkNotificationParams(id: ''));
  });

  setUp(() {
    mockInjector = _MockInjector();
    mockGetNotifications = _MockGetNotifications();
    mockMarkAsRead = _MockMarkNotificationAsRead();
    mockClearAll = _MockClearAllNotifications();
    when(() => mockInjector.get<NotificationsBloc>())
        .thenAnswer((_) => NotificationsBloc(mockGetNotifications, mockMarkAsRead, mockClearAll));
  });

  void stubNotifications(List<NotificationEntity> notifications) =>
      when(() => mockGetNotifications(any())).thenAnswer((_) async => Right(notifications));

  /// Uses the real module routes, so the filter sheet and the confirm dialog are covered too.
  Future<void> pumpPage(WidgetTester tester) => tester.pumpRouter(
    GoRouter(initialLocation: Routes.notifications, routes: const NotificationsRouter().getRouters(mockInjector)),
  );

  /// Actions are throttled for one second.
  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  }

  group('NotificationsPage', () {
    testWidgets('shows the loaded notifications', (tester) async {
      stubNotifications([notification('1'), notification('2', isRead: true)]);

      await pumpPage(tester);

      expect(find.text('Title 1'), findsOneWidget);
      expect(find.text('Message 2'), findsOneWidget);
    });

    testWidgets('shows the error message when loading fails', (tester) async {
      when(() => mockGetNotifications(any()))
          .thenAnswer((_) async => const Left(ServerFailure(message: 'Unavailable')));

      await pumpPage(tester);

      expect(find.text('Unavailable'), findsOneWidget);
    });

    testWidgets('loads the next page once when scrolled to the end', (tester) async {
      final firstPage = List.generate(Constants.defaultPageLimit, (index) => notification('${index + 1}'));
      when(() => mockGetNotifications(any())).thenAnswer((invocation) async {
        final params = invocation.positionalArguments.single as GetNotificationsParams;
        return Right(params.page == 1 ? firstPage : [notification('last')]);
      });
      await pumpPage(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(find.text('Title last'), findsOneWidget);
      final requests = verify(() => mockGetNotifications(captureAny())).captured.cast<GetNotificationsParams>();
      expect(requests.map((params) => params.page), [1, 2]);
    });

    testWidgets('marks a tapped unread notification as read', (tester) async {
      stubNotifications([notification('1'), notification('2', isRead: true)]);
      when(() => mockMarkAsRead(any())).thenAnswer((_) async => const Right(unit));
      await pumpPage(tester);

      await tapAndSettle(tester, find.text('Title 1'));

      final params = verify(() => mockMarkAsRead(captureAny())).captured.single as MarkNotificationParams;
      expect(params.id, '1');
      expect(find.text('Notification marked as read'), findsOneWidget);
      expect(tester.widget<Text>(find.text('Title 1')).style?.fontWeight, FontWeight.normal);
    });

    testWidgets('does nothing when a read notification is tapped', (tester) async {
      stubNotifications([notification('2', isRead: true)]);
      await pumpPage(tester);

      await tapAndSettle(tester, find.text('Title 2'));

      verifyNever(() => mockMarkAsRead(any()));
    });

    testWidgets('shows the error message and keeps the list when an action fails', (tester) async {
      stubNotifications([notification('1')]);
      when(() => mockMarkAsRead(any())).thenAnswer((_) async => const Left(ServerFailure(message: 'Not saved')));
      await pumpPage(tester);

      await tapAndSettle(tester, find.text('Title 1'));

      expect(find.text('Not saved'), findsOneWidget);
      expect(find.text('Title 1'), findsOneWidget);
    });

    testWidgets('filters the list by the option chosen in the sheet', (tester) async {
      stubNotifications([notification('1'), notification('2', isRead: true)]);
      await pumpPage(tester);

      await tapAndSettle(tester, find.byIcon(Icons.filter_list));
      await tapAndSettle(tester, find.text('Unread'));

      expect(find.text('Title 1'), findsOneWidget);
      expect(find.text('Title 2'), findsNothing);

      await tapAndSettle(tester, find.byIcon(Icons.filter_list));
      await tapAndSettle(tester, find.text('Read'));

      expect(find.text('Title 1'), findsNothing);
      expect(find.text('Title 2'), findsOneWidget);
    });

    testWidgets('clears all notifications after the dialog is confirmed', (tester) async {
      stubNotifications([notification('1')]);
      when(() => mockClearAll()).thenAnswer((_) async => const Right(unit));
      await pumpPage(tester);

      await tapAndSettle(tester, find.byIcon(Icons.delete_sweep_outlined));
      await tapAndSettle(tester, find.text('Clear'));

      verify(() => mockClearAll()).called(1);
      expect(find.text('Title 1'), findsNothing);
    });

    testWidgets('keeps the notifications when the dialog is cancelled', (tester) async {
      stubNotifications([notification('1')]);
      await pumpPage(tester);

      await tapAndSettle(tester, find.byIcon(Icons.delete_sweep_outlined));
      await tapAndSettle(tester, find.text('Cancel'));

      verifyNever(() => mockClearAll());
      expect(find.text('Title 1'), findsOneWidget);
    });
  });
}
