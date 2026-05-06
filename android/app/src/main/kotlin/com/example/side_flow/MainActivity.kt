package com.example.side_flow

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "side_flow/home_widget",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasPinnedWidget" -> {
                    val appWidgetManager = AppWidgetManager.getInstance(this)
                    val componentName = ComponentName(this, SideFlowAgendaWidgetProvider::class.java)
                    val widgetIds = appWidgetManager.getAppWidgetIds(componentName)
                    result.success(widgetIds.isNotEmpty())
                }

                else -> result.notImplemented()
            }
        }
    }
}
