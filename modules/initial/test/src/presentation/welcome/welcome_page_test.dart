import 'package:flutter_test/flutter_test.dart';
import 'package:initial/src/presentation/welcome/welcome_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';

import '../../../test_helpers/pump_router.dart';

void main() {
  group('WelcomePage', () {
    for (final (label, path) in const [
      ('Sign in via email', Routes.login),
      ('Sign in via Telegram', Routes.otpLogin),
    ]) {
      testWidgets('"$label" opens $path', (tester) async {
        await tester.pumpRouter(
          GoRouter(
            initialLocation: Routes.welcome,
            routes: [
              GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomePage()),
              for (final path in const [Routes.login, Routes.otpLogin])
                GoRoute(path: path, name: path, builder: (_, _) => Text(path)),
            ],
          ),
        );

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        // Let the 1 second throttle window of the button finish.
        await tester.pump(const Duration(seconds: 1));

        expect(find.text(path), findsOneWidget);
      });
    }
  });
}
