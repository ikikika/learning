package com.example.taskflow

import android.app.Application
import com.example.taskflow.data.TaskFlowDatabase
import com.example.taskflow.data.TaskFlowRepository

class TaskFlowApplication : Application() {
    val viewModelFactory by lazy {
        TaskFlowViewModelFactory(
            TaskFlowRepository(TaskFlowDatabase.create(this).taskFlowDao()),
            AppPreferences(this),
            DueDateNotifications(this),
        )
    }
}
