package uz.plugin.platform_methods

import android.app.Activity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterPluginBinding
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

/** Only the lifecycle: Dart calls [PlatformMethodsApi] through JNI, so there is no channel. */
class PlatformMethodsPlugin : FlutterPlugin, ActivityAware {
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPluginBinding) {
        PlatformMethodsApi.context = binding.applicationContext
    }

    // The application context outlives every engine, and another engine may still use it.
    override fun onDetachedFromEngine(binding: FlutterPluginBinding) = Unit

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        PlatformMethodsApi.activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        // Another engine may have attached its own activity since.
        if (PlatformMethodsApi.activity === activity) {
            PlatformMethodsApi.activity = null
        }
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()
}
