package com.abdurrahman.tasky

import android.appwidget.AppWidgetManager
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class TaskWidgetReceiver : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            // Resolve resource IDs dynamically to prevent 'R' import failures
            val layoutId = context.resources.getIdentifier("task_widget", "layout", context.packageName)
            val textListId = context.resources.getIdentifier("widget_task_list", "id", context.packageName)

            if (layoutId != 0 && textListId != 0) {
                val views = RemoteViews(context.packageName, layoutId).apply {
                    val tasksString = widgetData.getString("widget_tasks", "No tasks yet")
                    
                    val formattedTasks = if (tasksString.isNullOrEmpty()) {
                        "No tasks yet"
                    } else {
                        "• " + tasksString.replace("|", "\n• ")
                    }
                    
                    setTextViewText(textListId, formattedTasks)
                }
                
                appWidgetManager.updateAppWidget(widgetId, views)
            }
        }
    }
}