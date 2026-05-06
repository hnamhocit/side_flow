package com.example.side_flow

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.graphics.Paint
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class SideFlowAgendaWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.side_flow_agenda_widget).apply {
                val title = widgetData.getString("sf_widget_title", "Lịch hôm nay")
                val item1 = widgetData.getString("sf_widget_item_1", "")
                val item1Meta = widgetData.getString("sf_widget_item_1_meta", "")
                val item2 = widgetData.getString("sf_widget_item_2", "")
                val item2Meta = widgetData.getString("sf_widget_item_2_meta", "")
                val item3 = widgetData.getString("sf_widget_item_3", "")
                val item3Meta = widgetData.getString("sf_widget_item_3_meta", "")
                val isEmpty = widgetData.getString("sf_widget_empty", "false") == "true"
                val item1Color = widgetData.readColor("sf_widget_item_1_color", 0xFF0F172A.toInt())
                val item2Color = widgetData.readColor("sf_widget_item_2_color", 0xFF0F172A.toInt())
                val item3Color = widgetData.readColor("sf_widget_item_3_color", 0xFF0F172A.toInt())
                val item1Done = widgetData.getString("sf_widget_item_1_done", "false") == "true"
                val item2Done = widgetData.getString("sf_widget_item_2_done", "false") == "true"
                val item3Done = widgetData.getString("sf_widget_item_3_done", "false") == "true"

                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_item_1, item1)
                setTextViewText(R.id.widget_item_1_meta, item1Meta)
                setTextViewText(R.id.widget_item_2, item2)
                setTextViewText(R.id.widget_item_2_meta, item2Meta)
                setTextViewText(R.id.widget_item_3, item3)
                setTextViewText(R.id.widget_item_3_meta, item3Meta)
                setTextColor(R.id.widget_item_1, item1Color)
                setTextColor(R.id.widget_item_2, item2Color)
                setTextColor(R.id.widget_item_3, item3Color)
                setInt(
                    R.id.widget_item_1,
                    "setPaintFlags",
                    if (item1Done) Paint.STRIKE_THRU_TEXT_FLAG or Paint.ANTI_ALIAS_FLAG else Paint.ANTI_ALIAS_FLAG,
                )
                setInt(
                    R.id.widget_item_2,
                    "setPaintFlags",
                    if (item2Done) Paint.STRIKE_THRU_TEXT_FLAG or Paint.ANTI_ALIAS_FLAG else Paint.ANTI_ALIAS_FLAG,
                )
                setInt(
                    R.id.widget_item_3,
                    "setPaintFlags",
                    if (item3Done) Paint.STRIKE_THRU_TEXT_FLAG or Paint.ANTI_ALIAS_FLAG else Paint.ANTI_ALIAS_FLAG,
                )

                setViewVisibility(R.id.widget_item_1, if (item1.isNullOrBlank()) android.view.View.GONE else android.view.View.VISIBLE)
                setViewVisibility(R.id.widget_item_1_meta, if (item1.isNullOrBlank() || item1Meta.isNullOrBlank()) android.view.View.GONE else android.view.View.VISIBLE)
                setViewVisibility(R.id.widget_item_2, if (item2.isNullOrBlank()) android.view.View.GONE else android.view.View.VISIBLE)
                setViewVisibility(R.id.widget_item_2_meta, if (item2.isNullOrBlank() || item2Meta.isNullOrBlank()) android.view.View.GONE else android.view.View.VISIBLE)
                setViewVisibility(R.id.widget_item_3, if (item3.isNullOrBlank()) android.view.View.GONE else android.view.View.VISIBLE)
                setViewVisibility(R.id.widget_item_3_meta, if (item3.isNullOrBlank() || item3Meta.isNullOrBlank()) android.view.View.GONE else android.view.View.VISIBLE)
                setViewVisibility(R.id.widget_empty_state, if (isEmpty) android.view.View.VISIBLE else android.view.View.GONE)

                val launchIntent = Intent(
                    Intent.ACTION_VIEW,
                    Uri.parse("sideflow://app/calendar"),
                    context,
                    MainActivity::class.java,
                ).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }

                val pendingIntent = PendingIntent.getActivity(
                    context,
                    1001,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )

                val addIntent = Intent(
                    Intent.ACTION_VIEW,
                    Uri.parse("sideflow://app/calendar?create=1"),
                    context,
                    MainActivity::class.java,
                ).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }

                val addPendingIntent = PendingIntent.getActivity(
                    context,
                    1002,
                    addIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )

                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                setOnClickPendingIntent(R.id.widget_add_button, addPendingIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}

private fun SharedPreferences.readColor(key: String, defaultValue: Int): Int {
    val raw = all[key] ?: return defaultValue
    return when (raw) {
        is Int -> raw
        is Long -> raw.toInt()
        is String -> raw.toLongOrNull()?.toInt() ?: defaultValue
        is Float -> raw.toInt()
        else -> defaultValue
    }
}
