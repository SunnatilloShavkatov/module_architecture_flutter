import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Box<dynamic> box;
  late LocalSource localSource;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    box = await Hive.openBox<dynamic>('local_source_test', bytes: Uint8List(0));
    localSource = LocalSourceImpl(box, const FlutterSecureStorage());
  });

  tearDown(() => box.close());

  group('LocalSourceImpl', () {
    test('has safe defaults when nothing is stored', () async {
      expect(localSource.hasProfile, isFalse);
      expect(localSource.locale, isNull);
      expect(localSource.themeMode, ThemeMode.system);
      expect(localSource.firstName, '');
      expect(localSource.phone, '');
      expect(localSource.userId, 0);
      expect(await localSource.accessToken, isNull);
    });

    test('returns what was stored', () async {
      await localSource.setLocale('uz');
      await localSource.setFirstName('Test');
      await localSource.setPhone('+998900000000');
      await localSource.setUserId(7);

      expect(localSource.locale, 'uz');
      expect(localSource.firstName, 'Test');
      expect(localSource.phone, '+998900000000');
      expect(localSource.userId, 7);
      expect(localSource.hasProfile, isTrue);
    });

    test('keeps the access token in secure storage and never in the box', () async {
      await localSource.setAccessToken('fake-token');

      expect(await localSource.accessToken, 'fake-token');
      expect(box.values, isEmpty);
    });

    for (final mode in ThemeMode.values) {
      test('stores ThemeMode.${mode.name}', () async {
        await localSource.setThemeMode(mode);

        expect(localSource.themeMode, mode);
      });
    }

    test('falls back to the system theme for an unknown value', () async {
      await box.put(StorageKeys.themeMode, 'sepia');

      expect(localSource.themeMode, ThemeMode.system);
    });

    test('setValue, getValue and removeValue work with custom keys', () async {
      await localSource.setValue<int>(key: 'count', value: 3);
      expect(localSource.getValue<int>(key: 'count'), 3);

      await localSource.setValue<int>(key: 'count', value: null);
      expect(localSource.getValue<int>(key: 'count'), 3, reason: 'null must not overwrite a value');

      await localSource.removeValue(key: 'count');
      expect(localSource.getValue<int>(key: 'count'), isNull);
    });

    test('clear removes the user data and token but keeps locale and theme', () async {
      await localSource.setLocale('ru');
      await localSource.setThemeMode(ThemeMode.dark);
      await localSource.setFirstName('Test');
      await localSource.setPhone('+998900000000');
      await localSource.setUserId(7);
      await localSource.setAccessToken('fake-token');

      await localSource.clear();

      expect(box.keys, unorderedEquals([StorageKeys.locale, StorageKeys.themeMode]));
      expect(localSource.hasProfile, isFalse);
      expect(await localSource.accessToken, isNull);
      expect(localSource.locale, 'ru');
      expect(localSource.themeMode, ThemeMode.dark);
    });

    test('clear removes the token even when the box is empty', () async {
      await localSource.setAccessToken('fake-token');

      await localSource.clear();

      expect(await localSource.accessToken, isNull);
    });
  });
}
