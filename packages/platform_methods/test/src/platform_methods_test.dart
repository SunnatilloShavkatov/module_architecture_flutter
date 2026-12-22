import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_methods/platform_methods.dart';

class _FakePlatform extends PlatformMethodsPlatform {
  PlatformException? error;
  bool reviewRequested = false;
  String? openedAppStoreId;

  Future<T> _answer<T>(T value) async => error == null ? value : throw error!;

  @override
  Future<bool> isEmulator() => _answer(true);

  @override
  Future<String?> getDeviceId() => _answer('device-123');

  @override
  Future<bool> isReviewAvailable() => _answer(true);

  @override
  Future<void> requestReview() async {
    await _answer(null);
    reviewRequested = true;
  }

  @override
  Future<void> openStoreListing({String? appStoreId}) async {
    await _answer(null);
    openedAppStoreId = appStoreId;
  }
}

void main() {
  const PlatformMethods methods = PlatformMethods.instance;
  late _FakePlatform platform;

  setUp(() {
    final PlatformMethodsPlatform original = PlatformMethodsPlatform.instance;
    PlatformMethodsPlatform.instance = platform = _FakePlatform();
    addTearDown(() => PlatformMethodsPlatform.instance = original);
  });

  test('forwards every call to the platform', () async {
    expect(await methods.isEmulator(), isTrue);
    expect(await methods.getDeviceId(), 'device-123');
    expect(await methods.isReviewAvailable(), isTrue);

    await methods.requestReview();
    expect(platform.reviewRequested, isTrue);

    await methods.openStoreListing(appStoreId: '123456789');
    expect(platform.openedAppStoreId, '123456789');
  });

  test('maps PlatformException to ReviewException for review methods', () async {
    platform.error = PlatformException(code: 'REVIEW_UNAVAILABLE', message: 'No scene', details: 42);

    await expectLater(
      methods.isReviewAvailable(),
      throwsA(
        isA<ReviewException>()
            .having((e) => e.code, 'code', 'REVIEW_UNAVAILABLE')
            .having((e) => e.message, 'message', 'No scene')
            .having((e) => e.details, 'details', '42'),
      ),
    );
    await expectLater(methods.requestReview(), throwsA(isA<ReviewException>()));
    await expectLater(methods.openStoreListing(appStoreId: '1'), throwsA(isA<ReviewException>()));
  });

  test('propagates PlatformException for non-review methods', () async {
    platform.error = PlatformException(code: 'UNAVAILABLE', message: 'No id');

    await expectLater(methods.getDeviceId(), throwsA(isA<PlatformException>()));
    await expectLater(methods.isEmulator(), throwsA(isA<PlatformException>()));
  });

  test('unsupported platforms answer with safe defaults', () async {
    const platform = UnsupportedPlatformMethods();

    expect(await platform.isEmulator(), isFalse);
    expect(await platform.getDeviceId(), isNull);
    expect(await platform.isReviewAvailable(), isFalse);
    await expectLater(platform.requestReview(), completes);
    await expectLater(platform.openStoreListing(), completes);
  });
}
