import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';

extension PumpRouterExtension on WidgetTester {
  /// Pumps [router] with the same theme and localization setup as the real app.
  Future<void> pumpRouter(GoRouter router) async {
    addTearDown(router.dispose);
    await pumpWidget(
      MaterialApp.router(
        theme: lightTheme,
        routerConfig: router,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    );
    await pumpAndSettle();
  }
}
