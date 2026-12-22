import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/src/presentation/choose_theme_mode_sheet/choose_theme_mode_sheet.dart';
import 'package:profile/src/router/profile_router.dart';

import '../../../test_helpers/pump_router.dart';

class _MockInjector extends Mock implements Injector;

class _MockLocalSource extends Mock implements LocalSource;

void main() {
  late _MockLocalSource mockLocalSource;

  setUpAll(() => registerFallbackValue(ThemeMode.system));

  setUp(() {
    mockLocalSource = _MockLocalSource();
    when(() => mockLocalSource.setThemeMode(any())).thenAnswer((_) async {});
    // SettingsPage reads LocalSource from the global injector.
    AppInjector.instance.registerSingleton<LocalSource>(mockLocalSource);
  });

  tearDown(() => AppInjector.instance.unregister<LocalSource>());

  ThemeMode? appThemeMode(WidgetTester tester) => tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

  Future<void> openThemeSheet(WidgetTester tester) async {
    await tester.pumpRouter(
      GoRouter(initialLocation: Routes.settings, routes: const ProfileRouter().getRouters(_MockInjector())),
    );
    await tester.tap(find.text('Choose theme mode'));
    await tester.pumpAndSettle();
    expect(find.byType(ChooseThemeModeSheet), findsOneWidget);
  }

  group('SettingsPage', () {
    for (final (label, themeMode) in const [
      ('Device mode', ThemeMode.system),
      ('Dark mode', ThemeMode.dark),
      ('Light mode', ThemeMode.light),
    ]) {
      testWidgets('applies and stores $themeMode when "$label" is chosen', (tester) async {
        await openThemeSheet(tester);

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));

        expect(find.byType(ChooseThemeModeSheet), findsNothing);
        expect(appThemeMode(tester), themeMode);
        verify(() => mockLocalSource.setThemeMode(themeMode)).called(1);
      });
    }

    testWidgets('keeps the current theme when the sheet is dismissed', (tester) async {
      await openThemeSheet(tester);

      // Tap the barrier above the sheet.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(ChooseThemeModeSheet), findsNothing);
      expect(appThemeMode(tester), ThemeMode.light);
      verifyNever(() => mockLocalSource.setThemeMode(any()));
    });
  });
}
