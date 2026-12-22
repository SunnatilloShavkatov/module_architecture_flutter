import 'dart:async';

import 'package:flutter/services.dart';
import 'package:jni/jni.dart';
import 'package:platform_methods/src/bindings/platform_methods_api.g.dart';
import 'package:platform_methods/src/platform_interface/platform_methods_platform.dart';

/// Calls the Kotlin `PlatformMethodsApi` through JNI, with no method channel.
final class AndroidPlatformMethods extends PlatformMethodsPlatform {
  const new();

  @override
  Future<bool> isEmulator() async => PlatformMethodsApi.isEmulator;

  @override
  Future<String?> getDeviceId() => _call(PlatformMethodsApi.getDeviceId);

  @override
  Future<bool> isReviewAvailable() async => PlatformMethodsApi.isReviewAvailable;

  @override
  Future<void> requestReview() => _call(PlatformMethodsApi.requestReview);

  @override
  Future<void> openStoreListing({String? appStoreId}) => _call(PlatformMethodsApi.openStoreListing);

  Future<String?> _call(void Function(PlatformMethodsApi$ResultCallback callback) method) async {
    final completer = Completer<String?>();
    final callback = PlatformMethodsApi$ResultCallback.implement(
      $PlatformMethodsApi$ResultCallback(
        onResult: (JString? value) => completer.complete(value?.toDartString(releaseOriginal: true)),
        onResult$async: true,
        onError: (JString? code, JString? message, JString? details) => completer.completeError(
          PlatformException(
            code: code?.toDartString(releaseOriginal: true) ?? 'error',
            message: message?.toDartString(releaseOriginal: true),
            details: details?.toDartString(releaseOriginal: true),
          ),
        ),
        onError$async: true,
      ),
    );
    try {
      method(callback);
    } finally {
      // Kotlin holds its own reference until it answers.
      callback.release();
    }
    return await completer.future;
  }
}
