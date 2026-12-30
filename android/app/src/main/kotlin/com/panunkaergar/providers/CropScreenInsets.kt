package com.panunkaergar.providers

import android.app.Activity
import android.app.Application
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController

/**
 * Android 15+ forces edge-to-edge (and ignores the opt-out flag when targeting SDK 36),
 * so uCrop 2.2.x draws its toolbar under the status bar and the confirm tick becomes
 * unreachable. Pad the crop screen by the system bar insets instead.
 */
object CropScreenInsets {
    private const val UCROP_ACTIVITY = "com.yalantis.ucrop.UCropActivity"
    private const val EXTRA_TOOLBAR_COLOR = "com.yalantis.ucrop.ToolbarColor"
    private var registered = false

    fun register(application: Application) {
        if (registered || Build.VERSION.SDK_INT < Build.VERSION_CODES.VANILLA_ICE_CREAM) return
        registered = true
        application.registerActivityLifecycleCallbacks(object : Application.ActivityLifecycleCallbacks {
            override fun onActivityPostCreated(activity: Activity, savedInstanceState: Bundle?) {
                if (activity.javaClass.name == UCROP_ACTIVITY) applyInsets(activity)
            }

            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityStarted(activity: Activity) {}
            override fun onActivityResumed(activity: Activity) {}
            override fun onActivityPaused(activity: Activity) {}
            override fun onActivityStopped(activity: Activity) {}
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        })
    }

    private fun applyInsets(activity: Activity) {
        val content = activity.findViewById<View>(android.R.id.content) ?: return
        val window = activity.window
        window.decorView.setBackgroundColor(
            activity.intent.getIntExtra(EXTRA_TOOLBAR_COLOR, Color.BLACK)
        )
        window.insetsController?.setSystemBarsAppearance(
            0,
            WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS or
                WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS
        )
        // Listen at the top-level view so the padding does not depend on AppCompat
        // passing (or consuming) insets on the way down to the content view.
        window.decorView.setOnApplyWindowInsetsListener { decor, insets ->
            val bars = insets.getInsets(
                WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout()
            )
            content.setPadding(bars.left, bars.top, bars.right, bars.bottom)
            decor.onApplyWindowInsets(insets)
        }
        window.decorView.requestApplyInsets()
    }
}
