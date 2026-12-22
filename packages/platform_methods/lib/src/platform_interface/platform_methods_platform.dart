import 'package:platform_methods/src/platform_interface/native_platform_stub.dart'
    if (dart.library.ffi) 'package:platform_methods/src/platform_interface/native_platform.dart';

/// The native calls of one platform. A failed call throws a `PlatformException`.
abstract class PlatformMethodsPlatform {
  const new();

  /// Android and iOS call native code; elsewhere it is [UnsupportedPlatformMethods]. Tests replace it with a fake.
  static PlatformMethodsPlatform instance = createDefaultPlatform();

  Future<bool> isEmulator() => throw UnimplementedError('isEmulator() has not been implemented.');

  Future<String?> getDeviceId() => throw UnimplementedError('getDeviceId() has not been implemented.');

  Future<bool> isReviewAvailable() => throw UnimplementedError('isReviewAvailable() has not been implemented.');

  Future<void> requestReview() => throw UnimplementedError('requestReview() has not been implemented.');

  Future<void> openStoreListing({String? appStoreId}) =>
      throw UnimplementedError('openStoreListing() has not been implemented.');
}

/// Web and desktop: there is nothing to call.
final class UnsupportedPlatformMethods extends PlatformMethodsPlatform {
  const new();

  @override
  Future<bool> isEmulator() async => false;

  @override
  Future<String?> getDeviceId() async => null;

  @override
  Future<bool> isReviewAvailable() async => false;

  @override
  Future<void> requestReview() async {}

  @override
  Future<void> openStoreListing({String? appStoreId}) async {}
}
