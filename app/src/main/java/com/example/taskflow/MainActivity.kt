package com.example.taskflow

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.runtime.getValue
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.example.taskflow.ui.TaskFlowApp
import com.example.taskflow.ui.theme.TaskFlowTheme

class MainActivity : ComponentActivity() {
    private val taskFlowViewModel: TaskFlowViewModel by viewModels {
        (application as TaskFlowApplication).viewModelFactory
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            val darkTheme by taskFlowViewModel.darkTheme.collectAsStateWithLifecycle()
            TaskFlowTheme(darkTheme = darkTheme) {
                TaskFlowApp(viewModel = taskFlowViewModel)
            }
        }
    }
}
