package com.zesty.food

import android.app.Notification
import android.app.PendingIntent
import android.content.Context
import android.graphics.Color
import android.graphics.drawable.Icon
import android.os.Build
import com.istornz.live_activities.LiveActivityManager

/**
 * Builds the live order notification. The data comes from
 * `OrderLiveActivityService` in Dart, and `step` is the `OrderStatus` index.
 */
class OrderActivityManager(context: Context) : LiveActivityManager(context) {
    private val app = context.applicationContext

    override suspend fun buildNotification(
        notification: Notification.Builder,
        event: String,
        data: Map<String, Any>
    ): Notification {
        val step = (data["step"] as? Number)?.toInt() ?: 0
        val cancelled = step == STEP_CANCELLED
        val color = colorFor(step)

        notification
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(color)
            .setContentTitle(data["status"] as? String ?: "")
            .setContentText(data["message"] as? String)
            .setSubText(data["restaurant"] as? String)
            .setContentIntent(openApp())
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOngoing(true)

        if (Build.VERSION.SDK_INT >= 36) {
            // Asks Android to show this as a Live Update with a status bar chip.
            notification.extras.putBoolean(EXTRA_REQUEST_PROMOTED_ONGOING, true)
            notification.setShortCriticalText(chipTextFor(step))
            if (!cancelled) {
                notification.setStyle(
                    Notification.ProgressStyle()
                        .setProgressSegments(List(STEP_DELIVERED) {
                            Notification.ProgressStyle.Segment(SEGMENT_LENGTH).setColor(color)
                        })
                        .setProgressTrackerIcon(Icon.createWithResource(app, R.drawable.ic_delivery))
                        .setProgress(step * SEGMENT_LENGTH)
                )
            }
        } else if (!cancelled) {
            notification.setProgress(STEP_DELIVERED, step, false)
        }

        return notification.build()
    }

    private fun openApp(): PendingIntent? =
        app.packageManager.getLaunchIntentForPackage(app.packageName)?.let {
            PendingIntent.getActivity(
                app, 0, it, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

    private fun colorFor(step: Int) = Color.parseColor(
        when (step) {
            STEP_DELIVERED -> "#22C55E"
            STEP_CANCELLED -> "#EF4444"
            else -> "#FF6B35"
        }
    )

    /** The chip only fits a few characters. */
    private fun chipTextFor(step: Int) = when (step) {
        0 -> "Placed"
        1 -> "Cooking"
        2 -> "On way"
        STEP_DELIVERED -> "Arrived"
        else -> "Closed"
    }

    private companion object {
        const val STEP_DELIVERED = 3
        const val STEP_CANCELLED = 4
        const val SEGMENT_LENGTH = 100
        const val EXTRA_REQUEST_PROMOTED_ONGOING = "android.requestPromotedOngoing"
    }
}
