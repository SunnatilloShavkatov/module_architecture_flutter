package uz.plugin.platform_methods

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import com.google.android.play.core.review.ReviewManagerFactory

/** Google Play in-app review and the store page of this app. */
internal object InAppReview {
    private const val PLAY_STORE = "com.android.vending"

    fun hasPlayStore(context: Context): Boolean = try {
        context.packageManager.getApplicationInfo(PLAY_STORE, 0)
        true
    } catch (_: PackageManager.NameNotFoundException) {
        false
    }

    /** Calls [done] once, with the error when the review flow could not be shown. */
    fun request(context: Context, activity: () -> Activity?, done: (Exception?) -> Unit) {
        checkNotNull(activity()) { "Activity is unavailable" }
        val manager = ReviewManagerFactory.create(context)
        manager.requestReviewFlow().addOnCompleteListener { request ->
            // The activity may have been closed or recreated while Play answered.
            val current = activity()
            when {
                !request.isSuccessful -> done(request.exception ?: IllegalStateException())
                current == null -> done(IllegalStateException())
                else -> manager.launchReviewFlow(current, request.result).addOnCompleteListener { done(it.exception) }
            }
        }
    }

    fun openStoreListing(context: Context) {
        val market = view("market://details?id=${context.packageName}").setPackage(PLAY_STORE)
        val web = view("https://play.google.com/store/apps/details?id=${context.packageName}")
        context.startActivity(if (market.resolveActivity(context.packageManager) != null) market else web)
    }

    private fun view(url: String): Intent =
        Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
}
