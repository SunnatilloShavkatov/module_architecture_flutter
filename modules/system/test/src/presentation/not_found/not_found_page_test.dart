import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';
import 'package:system/src/presentation/not_found/not_found_page.dart';

import '../../../test_helpers/pump_router.dart';

void main() {
  testWidgets('NotFoundPage shows the message and goes back', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: Routes.initial, builder: (_, _) => const Text('previous page')),
        GoRoute(
          path: Routes.notFound,
          builder: (_, state) => NotFoundPage(settings: state),
        ),
      ],
    );
    await tester.pumpRouter(router);
    unawaited(router.push<void>(Routes.notFound));
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);

    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    // Let the 1 second throttle window of the button finish.
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Page not found'), findsNothing);
    expect(find.text('previous page'), findsOneWidget);
  });
}
