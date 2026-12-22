import 'dart:io' show Platform;

import 'package:platform_methods/src/platform_interface/platform_methods_android.dart';
import 'package:platform_methods/src/platform_interface/platform_methods_ios.dart';
import 'package:platform_methods/src/platform_interface/platform_methods_platform.dart';

PlatformMethodsPlatform createDefaultPlatform() {
  if (Platform.isAndroid) {
    return const AndroidPlatformMethods();
  }
  if (Platform.isIOS) {
    return const IosPlatformMethods();
  }
  return const UnsupportedPlatformMethods();
}
