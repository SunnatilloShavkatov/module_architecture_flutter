# platform_methods

Device id, emulator check and in-app review. Dart calls the native code directly (JNI on Android, FFI on iOS), with no
method channel.

| Part | File |
|---|---|
| Dart API | `lib/src/platform_methods.dart` |
| Android | `PlatformMethodsApi.kt` |
| iOS | `PlatformMethodsApi.swift`, mirrored by `platform_methods_api.h` |

After changing a native API, regenerate the bindings from the package root:

```bash
(cd example/android && ./gradlew :platform_methods:compileDebugKotlin)
dart run tool/jnigen.dart
dart run tool/ffigen.dart
```
