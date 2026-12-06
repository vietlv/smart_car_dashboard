package com.smartcar.dashboard

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Optional auto-start after boot. Reads the same flag Flutter writes through
 * shared_preferences (file "FlutterSharedPreferences", key "flutter.auto_start").
 *
 * Android 10+ restricts starting activities from the background; whether this works depends
 * on the head unit ROM. If the system blocks it, nothing happens and the app simply is not
 * auto-started.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        if (!prefs.getBoolean("flutter.auto_start", false)) return
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            context.startActivity(launch)
        } catch (e: Exception) {
            // blocked by the system: ignore
        }
    }
}
