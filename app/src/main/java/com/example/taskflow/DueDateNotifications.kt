package com.example.taskflow

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import com.example.taskflow.data.CardEntity

class DueDateNotifications(context: Context) {
    private val appContext = context.applicationContext
    private val alarmManager = appContext.getSystemService(AlarmManager::class.java)

    fun schedule(card: CardEntity) {
        cancel(card.id)
        val dueAt = card.dueDate ?: return
        if (dueAt <= System.currentTimeMillis()) return
        val pendingIntent = pendingIntent(card.id, card.title)
        alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, dueAt, pendingIntent)
    }

    fun cancel(cardId: String) {
        alarmManager.cancel(pendingIntent(cardId, ""))
    }

    private fun pendingIntent(cardId: String, title: String): PendingIntent {
        val intent = Intent(appContext, DueDateReceiver::class.java).apply {
            data = Uri.parse("taskflow://due/$cardId")
            putExtra(DueDateReceiver.EXTRA_CARD_ID, cardId)
            putExtra(DueDateReceiver.EXTRA_TITLE, title)
        }
        return PendingIntent.getBroadcast(
            appContext,
            cardId.hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}

class DueDateReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            return
        }

        val cardId = intent.getStringExtra(EXTRA_CARD_ID) ?: return
        val title = intent.getStringExtra(EXTRA_TITLE).orEmpty()
        val notificationManager = context.getSystemService(NotificationManager::class.java)
        notificationManager.createNotificationChannel(
            NotificationChannel(CHANNEL_ID, "Task due dates", NotificationManager.IMPORTANCE_DEFAULT),
        )
        val notification = Notification.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_menu_my_calendar)
            .setContentTitle("Task due")
            .setContentText(title)
            .setAutoCancel(true)
            .build()
        notificationManager.notify(cardId.hashCode(), notification)
    }

    companion object {
        const val EXTRA_CARD_ID = "card_id"
        const val EXTRA_TITLE = "card_title"
        const val CHANNEL_ID = "task_due_dates"
    }
}
