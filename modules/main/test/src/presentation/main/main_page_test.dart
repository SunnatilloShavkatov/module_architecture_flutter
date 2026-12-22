import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:main/src/router/main_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';

import '../../../test_helpers/pump_router.dart';

class _StubPageFactory implements PageFactory {
  const new(this.page);

  final Widget page;

  @override
  Widget create(Injector di) => page;
}

/// Hands out the page factories that other modules register in the real app.
class _FakeInjector extends Fake implements Injector {
  @override
  T get<T extends Object>({String? instanceName}) => switch (instanceName) {
    InstanceNameKeys.homeFactory => const _StubPageFactory(TextField(key: Key('home'))) as T,
    InstanceNameKeys.profileFactory => const _StubPageFactory(Text('profile page')) as T,
    _ => throw StateError('Unexpected instance name: $instanceName'),
  };
}

void main() {
  Future<void> pumpMain(WidgetTester tester) => tester.pumpRouter(
    GoRouter(initialLocation: Routes.mainHome, routes: const MainRouter().getRouters(_FakeInjector())),
  );

  int currentIndex(WidgetTester tester) =>
      tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).currentIndex;

  group('MainPage', () {
    testWidgets('starts on the home tab', (tester) async {
      await pumpMain(tester);

      expect(currentIndex(tester), 0);
      expect(find.byKey(const Key('home')), findsOneWidget);
      expect(find.text('profile page'), findsNothing);
    });

    testWidgets('opens the profile tab', (tester) async {
      await pumpMain(tester);

      await tester.tap(find.byIcon(Icons.person_rounded));
      await tester.pumpAndSettle();

      expect(currentIndex(tester), 3);
      expect(find.text('profile page'), findsOneWidget);
      expect(find.byKey(const Key('home')), findsNothing);
    });

    testWidgets('opens the units and resources tabs', (tester) async {
      await pumpMain(tester);

      await tester.tap(find.byIcon(Icons.route));
      await tester.pumpAndSettle();
      expect(currentIndex(tester), 1);

      await tester.tap(find.byIcon(Icons.book_rounded));
      // The resources tab shows an endless progress indicator, so pumpAndSettle would time out.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(currentIndex(tester), 2);
      expect(find.byType(ModalProgressHUD), findsOneWidget);
    });

    testWidgets('keeps the state of a tab while another one is open', (tester) async {
      await pumpMain(tester);
      await tester.enterText(find.byKey(const Key('home')), 'draft');

      await tester.tap(find.byIcon(Icons.person_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();

      expect(currentIndex(tester), 0);
      expect(find.text('draft'), findsOneWidget);
    });
  });
}
