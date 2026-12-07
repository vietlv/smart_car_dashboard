package com.smartcar.dashboard

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build

/**
 * All interaction with other Android apps goes through here: package detection, ACTION_VIEW
 * intents, Play Store links. No Accessibility Service and no special permissions are used;
 * we only start the user-visible activities of other apps with standard intents.
 *
 * Package visibility (Android 11+) requires the <queries> block in AndroidManifest.xml.
 */
class AppLauncher(private val activity: Activity) {

    private val pm get() = activity.packageManager

    /** Installed AND launchable (has a launcher activity visible to us). */
    fun isAppInstalled(packageName: String?): Boolean {
        if (packageName.isNullOrBlank()) return false
        return try {
            pm.getLaunchIntentForPackage(packageName) != null
        } catch (e: Exception) {
            false
        }
    }

    /** True when at least one installed app can handle ACTION_VIEW for [uri]. */
    fun canHandleUri(uri: String?): Boolean {
        if (uri.isNullOrBlank()) return false
        return try {
            Intent(Intent.ACTION_VIEW, Uri.parse(uri)).resolveActivity(pm) != null
        } catch (e: Exception) {
            false
        }
    }

    /**
     * Returns "app" when [packageName] handled it, "fallback" when another handler did,
     * "failed" when nothing could. Never throws.
     */
    fun openUri(uri: String?, packageName: String?): String {
        if (uri.isNullOrBlank()) return "failed"
        val parsed = Uri.parse(uri)

        if (!packageName.isNullOrBlank()) {
            try {
                activity.startActivity(
                    Intent(Intent.ACTION_VIEW, parsed)
                        .setPackage(packageName)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
                return "app"
            } catch (e: ActivityNotFoundException) {
                // package missing or does not handle this URI: fall through to any handler
            } catch (e: SecurityException) {
                // same
            }
        }

        return try {
            activity.startActivity(
                Intent(Intent.ACTION_VIEW, parsed).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
            "fallback"
        } catch (e: ActivityNotFoundException) {
            "failed"
        } catch (e: SecurityException) {
            "failed"
        }
    }

    fun openApp(packageName: String?): Boolean {
        if (packageName.isNullOrBlank()) return false
        return try {
            val intent = pm.getLaunchIntentForPackage(packageName) ?: return false
            activity.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            true
        } catch (e: Exception) {
            false
        }
    }

    /** market:// first (Play Store app), https:// as fallback (any browser). */
    fun openPlayStore(packageName: String?): Boolean {
        if (packageName.isNullOrBlank()) return false
        val market = Uri.parse("market://details?id=$packageName")
        val web = Uri.parse("https://play.google.com/store/apps/details?id=$packageName")
        for (uri in listOf(market, web)) {
            try {
                activity.startActivity(
                    Intent(Intent.ACTION_VIEW, uri).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
                return true
            } catch (e: ActivityNotFoundException) {
                continue
            }
        }
        return false
    }

    // Only these system actions can be started from Dart: dialer, voice assistant.
    private val allowedActions = setOf(
        Intent.ACTION_DIAL,
        "android.intent.action.VOICE_COMMAND",
        Intent.ACTION_ASSIST
    )

    private fun actionIntent(action: String, uri: String?): Intent {
        val intent = if (uri.isNullOrBlank()) Intent(action) else Intent(action, Uri.parse(uri))
        return intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }

    fun canHandleAction(action: String?, uri: String?): Boolean {
        if (action == null || action !in allowedActions) return false
        return try {
            actionIntent(action, uri).resolveActivity(pm) != null
        } catch (e: Exception) {
            false
        }
    }

    fun startAction(action: String?, uri: String?): Boolean {
        if (action == null || action !in allowedActions) return false
        return try {
            activity.startActivity(actionIntent(action, uri))
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (e: SecurityException) {
            false
        }
    }

    /** Whether this activity is currently shown in split-screen / multi-window mode. */
    fun isInMultiWindowMode(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && activity.isInMultiWindowMode
}
