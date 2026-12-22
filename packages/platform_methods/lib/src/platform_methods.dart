import 'package:flutter/services.dart';
import 'package:platform_methods/src/platform_interface/platform_methods_platform.dart';
import 'package:platform_methods/src/review_exception.dart';

class PlatformMethods {
  const new _();

  static const PlatformMethods instance = PlatformMethods._();

  PlatformMethodsPlatform get _platform => PlatformMethodsPlatform.instance;

  Future<bool> isEmulator() => _platform.isEmulator();

  Future<String?> getDeviceId() => _platform.getDeviceId();

  Future<bool> isReviewAvailable() => _guardReview(_platform.isReviewAvailable);

  Future<void> requestReview() => _guardReview(_platform.requestReview);

  /// [appStoreId] is required on iOS and ignored on Android.
  Future<void> openStoreListing({String? appStoreId}) =>
      _guardReview(() => _platform.openStoreListing(appStoreId: appStoreId));

  Future<T> _guardReview<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw ReviewException(code: e.code, message: e.message ?? '', details: e.details?.toString());
    }
  }
}
