package com.smartcar.dashboard

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * AudioServiceActivity (from audio_service) lets the MediaSession keep working while the
 * activity is in the background, e.g. while Google Maps is in front.
 */
class MainActivity : AudioServiceActivity() {

    private val channelName = "smartcar/native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val launcher = AppLauncher(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result -> handle(launcher, call, result) }
    }

    private fun handle(launcher: AppLauncher, call: MethodCall, result: MethodChannel.Result) {
        val pkg = call.argument<String>("package")
        val uri = call.argument<String>("uri")
        val action = call.argument<String>("action")
        when (call.method) {
            "canHandleAction" -> result.success(launcher.canHandleAction(action, uri))
            "startAction" -> result.success(launcher.startAction(action, uri))
            "isAppInstalled" -> result.success(launcher.isAppInstalled(pkg))
            "canHandleUri" -> result.success(launcher.canHandleUri(uri))
            "openUri" -> result.success(launcher.openUri(uri, pkg))
            "openApp" -> result.success(launcher.openApp(pkg))
            "openPlayStore" -> result.success(launcher.openPlayStore(pkg))
            "isInMultiWindowMode" -> result.success(launcher.isInMultiWindowMode())
            else -> result.notImplemented()
        }
    }
}
