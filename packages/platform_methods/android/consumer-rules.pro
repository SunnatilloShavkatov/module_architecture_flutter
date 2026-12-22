# Dart reaches these classes only through JNI (lib/src/bindings), so R8 must keep their names and members.
-keep class uz.plugin.platform_methods.PlatformMethodsApi { *; }
-keep interface uz.plugin.platform_methods.PlatformMethodsApi$* { *; }
