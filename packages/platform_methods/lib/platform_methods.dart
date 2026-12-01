import 'package:platform_methods/platform_methods_platform_interface.dart';

export 'package:platform_methods/review_exception.dart';

class PlatformMethods {
  const new _();

  static PlatformMethods get instance => _instance;
  static const PlatformMethods _instance = PlatformMethods._();

  Future<bool> isEmulator() => PlatformMethodsPlatform.instance.isEmulator();

  Future<String?> getDeviceId() => PlatformMethodsPlatform.instance.getDeviceId();

  Future<bool> isReviewAvailable() => PlatformMethodsPlatform.instance.isReviewAvailable();

  Future<void> requestReview() => PlatformMethodsPlatform.instance.requestReview();

  Future<void> openStoreListing({String? appStoreId}) =>
      PlatformMethodsPlatform.instance.openStoreListing(appStoreId: appStoreId);
}
