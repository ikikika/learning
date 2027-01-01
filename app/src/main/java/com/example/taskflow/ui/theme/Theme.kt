package com.example.taskflow.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val LightColors = lightColorScheme(
    primary = Color(0xFF4B5FC7),
    onPrimary = Color.White,
    secondary = Color(0xFF596477),
    tertiary = Color(0xFF8A4F72),
    background = Color(0xFFF7F7FB),
    surface = Color(0xFFFFFFFF),
    error = Color(0xFFBA1A1A),
)

private val DarkColors = darkColorScheme(
    primary = Color(0xFFB9C2FF),
    secondary = Color(0xFFBEC6DC),
    tertiary = Color(0xFFFFB0D8),
)

@Composable
fun TaskFlowTheme(darkTheme: Boolean, content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = if (darkTheme) DarkColors else LightColors,
        typography = MaterialTheme.typography,
        content = content,
    )
}
