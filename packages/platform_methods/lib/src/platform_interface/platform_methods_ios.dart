import 'dart:async';
import 'dart:ffi' as ffi;

import 'package:flutter/services.dart';
import 'package:objective_c/objective_c.dart' as objc;
import 'package:platform_methods/src/bindings/platform_methods_ios.g.dart';
import 'package:platform_methods/src/platform_interface/platform_methods_platform.dart';

typedef _ResultBlock =
    objc.ObjCBlock<ffi.Void Function(objc.NSString?, objc.NSString?, objc.NSString?, objc.NSString?)>;

/// Calls the Swift `PlatformMethodsApi` through the Objective-C runtime, with no method channel.
final class IosPlatformMethods extends PlatformMethodsPlatform {
  const new();

  @override
  Future<bool> isEmulator() async => PlatformMethodsApi.isEmulator();

  @override
  Future<String?> getDeviceId() => _call(PlatformMethodsApi.getDeviceIdWithCallback);

  @override
  Future<bool> isReviewAvailable() async => PlatformMethodsApi.isReviewAvailable();

  @override
  Future<void> requestReview() => _call(PlatformMethodsApi.requestReviewWithCallback);

  @override
  Future<void> openStoreListing({String? appStoreId}) =>
      _call((callback) => PlatformMethodsApi.openStoreListing(appStoreId?.toNSString(), callback: callback));

  Future<String?> _call(void Function(_ResultBlock callback) method) async {
    final completer = Completer<String?>();
    method(
      ObjCBlock_ffiVoid_NSString_NSString_NSString_NSString.listener((
        objc.NSString? value,
        objc.NSString? code,
        objc.NSString? message,
        objc.NSString? details,
      ) {
        if (code == null) {
          completer.complete(value?.toDartString());
        } else {
          completer.completeError(
            PlatformException(
              code: code.toDartString(),
              message: message?.toDartString(),
              details: details?.toDartString(),
            ),
          );
        }
      }),
    );
    return await completer.future;
  }
}
