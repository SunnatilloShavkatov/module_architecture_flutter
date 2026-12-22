import Flutter

/// Only the registration: Dart calls `PlatformMethodsApi` through the Objective-C runtime, so there is no channel.
public final class PlatformMethodsPlugin: NSObject, FlutterPlugin {
    /// Dart looks the class up by name; this reference keeps it out of the linker's dead-code stripping.
    private let api = PlatformMethodsApi.self

    public static func register(with registrar: FlutterPluginRegistrar) {
        registrar.publish(PlatformMethodsPlugin())
    }
}
