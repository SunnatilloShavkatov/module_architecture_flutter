import 'package:platform_methods/src/platform_interface/platform_methods_platform.dart';

/// The platform of targets without `dart:ffi` (web).
PlatformMethodsPlatform createDefaultPlatform() => const UnsupportedPlatformMethods();
