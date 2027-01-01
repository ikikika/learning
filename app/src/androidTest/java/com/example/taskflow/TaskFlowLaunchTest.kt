package com.example.taskflow

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithText
import org.junit.Rule
import org.junit.Test

class TaskFlowLaunchTest {
    @get:Rule
    val composeRule = createAndroidComposeRule<MainActivity>()

    @Test
    fun firstLaunchShowsLocalDemoSignIn() {
        composeRule.onNodeWithText("TaskFlow").assertIsDisplayed()
        composeRule.onNodeWithText("Continue as demo admin").assertIsDisplayed()
    }
}
