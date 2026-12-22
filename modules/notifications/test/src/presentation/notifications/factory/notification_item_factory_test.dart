import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notifications/src/presentation/notifications/factory/notification_item_factory.dart';

void main() {
  Future<void> pumpItem(WidgetTester tester, NotificationItemArgs args) => tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      home: Scaffold(body: const NotificationItemFactory().create(args)),
    ),
  );

  FontWeight? titleWeight(WidgetTester tester) => tester.widget<Text>(find.text('Title')).style?.fontWeight;

  group('NotificationItemFactory', () {
    testWidgets('builds an unread item with a bold title and forwards taps', (tester) async {
      int tapCount = 0;
      await pumpItem(
        tester,
        NotificationItemArgs(id: '1', title: 'Title', message: 'Message', isRead: false, onTap: () => tapCount++),
      );

      await tester.tap(find.text('Message'));

      expect(tapCount, 1);
      expect(titleWeight(tester), FontWeight.bold);
    });

    testWidgets('builds a read item with a regular title', (tester) async {
      await pumpItem(tester, const NotificationItemArgs(id: '1', title: 'Title', message: 'Message', isRead: true));

      expect(find.text('Message'), findsOneWidget);
      expect(titleWeight(tester), FontWeight.normal);
    });
  });
}
