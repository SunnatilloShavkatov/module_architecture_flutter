import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPage;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';

const String _path = '/details/:id';

Widget _content(BuildContext context, GoRouterState state) => const SizedBox(height: 100, child: Text('content'));

void main() {
  Object? popResult;

  setUp(() => popResult = null);

  Future<void> open(WidgetTester tester, GoRoute route) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('base')),
        ),
        route,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    unawaited(router.push<Object?>('/details/7?tab=info').then((value) => popResult = value));
    await tester.pumpAndSettle();
    expect(find.text('content'), findsOneWidget);
  }

  RouteSettings settingsOf(WidgetTester tester) => ModalRoute.settingsOf(tester.element(find.text('content')))!;

  Future<void> tapOutside(WidgetTester tester) async {
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
  }

  group('page settings', () {
    final cases = <(String, GoRoute Function({String? name}), Matcher)>[
      (
        'CupertinoRoute',
        ({name}) => CupertinoRoute(path: _path, name: name, builder: _content),
        isA<CupertinoPage<void>>(),
      ),
      (
        'SlideUpTransitionRoute',
        ({name}) => SlideUpTransitionRoute(path: _path, name: name, builder: _content),
        isA<SlideUpTransitionPage<void>>(),
      ),
      (
        'MaterialDialogRoute',
        ({name}) => MaterialDialogRoute<bool>(path: _path, name: name, builder: _content),
        isA<MaterialDialogPage<bool>>(),
      ),
      (
        'MaterialSheetRoute',
        ({name}) => MaterialSheetRoute(path: _path, name: name, builder: _content),
        isA<MaterialSheetPage<dynamic>>(),
      ),
    ];

    for (final (label, createRoute, isExpectedPage) in cases) {
      testWidgets('$label passes name and parameters to its page', (tester) async {
        await open(tester, createRoute(name: 'details'));

        final settings = settingsOf(tester);
        expect(settings, isExpectedPage);
        expect(settings.name, 'details');
        expect(settings.arguments, {'id': '7', 'tab': 'info'});
      });

      testWidgets('$label falls back to the path when it has no name', (tester) async {
        await open(tester, createRoute());

        expect(settingsOf(tester).name, _path);
      });
    }
  });

  testWidgets('SlideUpTransitionRoute slides in from the bottom', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('base')),
        ),
        SlideUpTransitionRoute(
          path: '/up',
          builder: (_, _) => const Scaffold(body: Text('content')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    unawaited(router.push<void>('/up'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final double startTop = tester.getTopLeft(find.text('content')).dy;
    await tester.pumpAndSettle();
    final double endTop = tester.getTopLeft(find.text('content')).dy;

    expect(startTop, greaterThan(endTop));
    expect(endTop, 0);
  });

  group('MaterialDialogRoute', () {
    testWidgets('returns the popped value', (tester) async {
      await open(tester, MaterialDialogRoute<bool>(path: _path, builder: _content));

      tester.element(find.text('content')).pop(true);
      await tester.pumpAndSettle();

      expect(popResult, isTrue);
      expect(find.text('content'), findsNothing);
    });

    testWidgets('closes on a tap outside by default', (tester) async {
      await open(
        tester,
        MaterialDialogRoute<bool>(
          path: _path,
          builder: (_, _) => const Center(child: Text('content')),
        ),
      );

      await tapOutside(tester);

      expect(find.text('content'), findsNothing);
      expect(popResult, isNull);
    });

    testWidgets('stays open on a tap outside when it is not dismissible', (tester) async {
      await open(
        tester,
        MaterialDialogRoute<bool>(
          path: _path,
          barrierDismissible: false,
          builder: (_, _) => const Center(child: Text('content')),
        ),
      );

      await tapOutside(tester);

      expect(find.text('content'), findsOneWidget);
    });
  });

  group('MaterialSheetRoute', () {
    testWidgets('returns the popped value', (tester) async {
      await open(tester, MaterialSheetRoute(path: _path, builder: _content));

      tester.element(find.text('content')).pop('picked');
      await tester.pumpAndSettle();

      expect(popResult, 'picked');
      expect(find.text('content'), findsNothing);
    });

    testWidgets('closes on a tap outside by default', (tester) async {
      await open(tester, MaterialSheetRoute(path: _path, builder: _content));

      await tapOutside(tester);

      expect(find.text('content'), findsNothing);
    });

    testWidgets('stays open on a tap outside when it is not dismissible', (tester) async {
      await open(tester, MaterialSheetRoute(path: _path, isDismissible: false, builder: _content));

      await tapOutside(tester);

      expect(find.text('content'), findsOneWidget);
    });
  });
}
