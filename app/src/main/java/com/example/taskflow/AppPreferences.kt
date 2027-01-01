package com.example.taskflow

import android.content.Context

class AppPreferences(context: Context) {
    private val preferences = context.getSharedPreferences("taskflow_preferences", Context.MODE_PRIVATE)

    fun userName(): String? = preferences.getString("user_name", null)
    fun userRole(): String = preferences.getString("user_role", "Member") ?: "Member"
    fun saveUser(name: String, role: String) {
        preferences.edit().putString("user_name", name).putString("user_role", role).apply()
    }

    fun signOut() {
        preferences.edit().remove("user_name").remove("user_role").apply()
    }

    fun isDarkTheme(): Boolean = preferences.getBoolean("dark_theme", false)
    fun setDarkTheme(dark: Boolean) {
        preferences.edit().putBoolean("dark_theme", dark).apply()
    }
}
