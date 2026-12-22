import 'package:components/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:material_ui/material_ui.dart';

void main() {
  const tOptions = AppOptions(themeMode: ThemeMode.light, locale: Locale('en'));

  group('AppOptions', () {
    test('copyWith replaces only the given fields', () {
      expect(
        tOptions.copyWith(themeMode: ThemeMode.dark),
        const AppOptions(themeMode: ThemeMode.dark, locale: Locale('en')),
      );
      expect(
        tOptions.copyWith(locale: const Locale('uz')),
        const AppOptions(themeMode: ThemeMode.light, locale: Locale('uz')),
      );
      expect(tOptions.copyWith(), tOptions);
    });

    test('compares by value', () {
      expect(tOptions.copyWith().hashCode, tOptions.hashCode);
      expect(tOptions, isNot(tOptions.copyWith(themeMode: ThemeMode.dark)));
      expect(tOptions, isNot(tOptions.copyWith(locale: const Locale('ru'))));
    });
  });

  group('ModelBinding', () {
    late BuildContext descendant;
    late int buildCount;

    // One instance for all pumps, so that it rebuilds only when the inherited options change.
    final child = Builder(
      builder: (context) {
        descendant = context;
        buildCount++;
        return Text('${context.options.themeMode.name} ${context.options.locale}', textDirection: TextDirection.ltr);
      },
    );

    setUp(() {
      buildCount = 0;
      final defaultLocale = Intl.defaultLocale;
      addTearDown(() => Intl.defaultLocale = defaultLocale);
    });

    testWidgets('exposes the initial options to descendants', (tester) async {
      await tester.pumpWidget(ModelBinding(initialModel: tOptions, child: child));

      expect(find.text('light en'), findsOneWidget);
      expect(AppOptions.of(descendant, listen: false), tOptions);
    });

    testWidgets('setThemeMode rebuilds descendants and keeps the locale', (tester) async {
      await tester.pumpWidget(ModelBinding(initialModel: tOptions, child: child));

      descendant.setThemeMode(ThemeMode.dark);
      await tester.pump();

      expect(find.text('dark en'), findsOneWidget);
    });

    testWidgets('setLocale rebuilds descendants and updates the default Intl locale', (tester) async {
      await tester.pumpWidget(ModelBinding(initialModel: tOptions, child: child));
      await tester.pump();

      descendant.setLocale(const Locale('ru'));
      await tester.pump();

      expect(find.text('light ru'), findsOneWidget);
      expect(Intl.defaultLocale, 'ru');
    });

    testWidgets('does not rebuild descendants when the options stay the same', (tester) async {
      await tester.pumpWidget(ModelBinding(initialModel: tOptions, child: child));

      AppOptions.update(descendant, tOptions.copyWith());
      await tester.pump();

      expect(buildCount, 1);
    });

    testWidgets('takes over a new initial model', (tester) async {
      await tester.pumpWidget(ModelBinding(initialModel: tOptions, child: child));
      await tester.pumpWidget(
        ModelBinding(
          initialModel: tOptions.copyWith(themeMode: ThemeMode.dark),
          child: child,
        ),
      );

      expect(find.text('dark en'), findsOneWidget);
    });

    testWidgets('AppOptions.of asserts when there is no ModelBinding', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox.shrink();
          },
        ),
      );

      expect(() => AppOptions.of(context), throwsAssertionError);
      expect(() => AppOptions.of(context, listen: false), throwsAssertionError);
      expect(() => AppOptions.update(context, tOptions), throwsAssertionError);
    });
  });
}
