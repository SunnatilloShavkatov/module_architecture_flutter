import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';

extension PumpRouterExtension on WidgetTester {
  /// Pumps [router] with the same theme, localization and options setup as the real app.
  Future<void> pumpRouter(GoRouter router) async {
    addTearDown(router.dispose);
    await pumpWidget(
      ModelBinding(
        initialModel: const AppOptions(themeMode: ThemeMode.light, locale: Locale('en')),
        child: Builder(
          builder: (context) => MaterialApp.router(
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: context.options.themeMode,
            routerConfig: router,
            locale: context.options.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }
}
