package dev.kidpech.screen_security

import android.app.Activity
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** KidpechScreenSecurityPlugin */
class KidpechScreenSecurityPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware {

    private lateinit var channel: MethodChannel
    private var activity: Activity? = null

    // Remembered so a recreated Activity gets FLAG_SECURE again.
    private var secure = false

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "kidpech_screen_security")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "enableScreenSecurity" -> {
                val act = activity
                if (act != null) {
                    act.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    secure = true
                    result.success(null)
                } else {
                    result.error("NO_ACTIVITY", "Activity is not available", null)
                }
            }
            "disableScreenSecurity" -> {
                val act = activity
                if (act != null) {
                    act.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    secure = false
                    result.success(null)
                } else {
                    result.error("NO_ACTIVITY", "Activity is not available", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        attach(binding.activity)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        attach(binding.activity)
    }

    private fun attach(act: Activity) {
        activity = act
        if (secure) act.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
