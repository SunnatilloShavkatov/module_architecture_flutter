import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_methods/platform_methods.dart';
import 'package:platform_methods/platform_methods_platform_interface.dart';
import 'package:platform_methods/src/messages.g.dart';
import 'package:platform_methods/src/platform_methods_native_interop.dart';

class _FakeHostApi extends PlatformMethodsHostApi {
  bool emulatorResult = false;
  String? deviceIdResult;
  bool reviewAvailableResult = false;
  PlatformException? errorToThrow;
  String? openedAppStoreId;
  bool requestReviewCalled = false;

  @override
  Future<bool> isEmulator() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return emulatorResult;
  }

  @override
  Future<String?> getDeviceId() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return deviceIdResult;
  }

  @override
  Future<bool> isReviewAvailable() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return reviewAvailableResult;
  }

  @override
  Future<void> requestReview() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    requestReviewCalled = true;
  }

  @override
  Future<void> openStoreListing(String? appStoreId) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    openedAppStoreId = appStoreId;
  }
}

void main() {
  group('NativeInteropPlatformMethods', () {
    late _FakeHostApi fakeApi;
    late NativeInteropPlatformMethods platform;

    setUp(() {
      fakeApi = _FakeHostApi();
      platform = NativeInteropPlatformMethods(api: fakeApi);
    });

    test('forwards device and review calls to host API', () async {
      fakeApi
        ..emulatorResult = true
        ..deviceIdResult = 'device-123'
        ..reviewAvailableResult = true;

      expect(await platform.isEmulator(), isTrue);
      expect(await platform.getDeviceId(), 'device-123');
      expect(await platform.isReviewAvailable(), isTrue);

      await platform.requestReview();
      expect(fakeApi.requestReviewCalled, isTrue);

      await platform.openStoreListing(appStoreId: '123456789');
      expect(fakeApi.openedAppStoreId, '123456789');
    });

    test('maps PlatformException to ReviewException for review methods', () async {
      fakeApi.errorToThrow = PlatformException(code: 'REVIEW_UNAVAILABLE', message: 'No scene', details: 42);

      await expectLater(
        platform.isReviewAvailable(),
        throwsA(
          isA<ReviewException>()
              .having((e) => e.code, 'code', 'REVIEW_UNAVAILABLE')
              .having((e) => e.message, 'message', 'No scene')
              .having((e) => e.details, 'details', '42'),
        ),
      );
      await expectLater(platform.requestReview(), throwsA(isA<ReviewException>()));
      await expectLater(platform.openStoreListing(appStoreId: '1'), throwsA(isA<ReviewException>()));
    });

    test('propagates PlatformException for non-review methods', () async {
      fakeApi.errorToThrow = PlatformException(code: 'UNAVAILABLE', message: 'No id');

      await expectLater(platform.getDeviceId(), throwsA(isA<PlatformException>()));
      await expectLater(platform.isEmulator(), throwsA(isA<PlatformException>()));
    });

    test('PlatformMethods.instance delegates to PlatformMethodsPlatform.instance', () async {
      final PlatformMethodsPlatform original = PlatformMethodsPlatform.instance;
      PlatformMethodsPlatform.instance = platform;
      addTearDown(() => PlatformMethodsPlatform.instance = original);

      fakeApi
        ..emulatorResult = true
        ..deviceIdResult = 'abc';
      expect(await PlatformMethods.instance.isEmulator(), isTrue);
      expect(await PlatformMethods.instance.getDeviceId(), 'abc');
    });
  });
}
