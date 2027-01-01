@file:OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)

package com.example.taskflow.ui

import android.Manifest
import android.app.NotificationManager
import android.content.pm.PackageManager
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowForward
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.DarkMode
import androidx.compose.material.icons.filled.EventBusy
import androidx.compose.material.icons.filled.FactCheck
import androidx.compose.material.icons.filled.LightMode
import androidx.compose.material.icons.filled.Logout
import androidx.compose.material.icons.filled.Workspaces
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.taskflow.DashboardMetrics
import com.example.taskflow.data.BoardEntity
import com.example.taskflow.data.CardEntity
import com.example.taskflow.data.ColumnEntity
import com.example.taskflow.dashboardMetrics

@Composable
fun LoginScreen(onSignIn: (String, String) -> Unit) {
    var name by rememberSaveable { mutableStateOf("") }
    var role by rememberSaveable { mutableStateOf("Member") }

    Scaffold { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(horizontal = 28.dp).verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Icon(Icons.Default.Workspaces, contentDescription = null, modifier = Modifier.size(52.dp), tint = MaterialTheme.colorScheme.primary)
            Spacer(Modifier.height(12.dp))
            Text("TaskFlow", style = MaterialTheme.typography.headlineLarge, fontWeight = FontWeight.Bold)
            Text("Make teamwork feel organized.", color = MaterialTheme.colorScheme.onSurfaceVariant)
            Spacer(Modifier.height(28.dp))
            androidx.compose.material3.OutlinedTextField(
                value = name,
                onValueChange = { name = it },
                modifier = Modifier.fillMaxWidth(),
                label = { Text("Your name") },
                singleLine = true,
            )
            Spacer(Modifier.height(12.dp))
            Text("Try a local demo profile", modifier = Modifier.fillMaxWidth(), style = MaterialTheme.typography.titleSmall)
            listOf("Admin", "Member", "Viewer").forEach { option ->
                Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                    RadioButton(selected = role == option, onClick = { role = option })
                    Text(option)
                }
            }
            Spacer(Modifier.height(8.dp))
            Button(
                onClick = { onSignIn(name, role) },
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text("Continue locally")
                Spacer(Modifier.size(8.dp))
                Icon(Icons.Default.ArrowForward, contentDescription = null)
            }
            TextButton(onClick = { onSignIn("Alex Morgan", "Admin") }) {
                Text("Continue as demo admin")
            }
            Text(
                "Demo profiles are stored only on this device. This is not a secure account system.",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
    }
}

@Composable
fun DashboardScreen(
    userName: String,
    boards: List<BoardEntity>,
    columns: List<ColumnEntity>,
    cards: List<CardEntity>,
    onOpenBoards: () -> Unit,
) {
    val doneColumnIds = columns.filter { it.name.contains("done", ignoreCase = true) }.map { it.id }.toSet()
    val metrics = dashboardMetrics(cards, doneColumnIds)
    val boardColumnIds = columns.associate { it.id to it.boardId }
    val cardsByColumn = cards.groupingBy { it.columnId }.eachCount()

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Column {
                        Text("Overview")
                        Text("Welcome back, $userName", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                },
            )
        },
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(horizontal = 16.dp).verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                MetricCard("Open tasks", "${metrics.total - metrics.completed}", Icons.Default.FactCheck, Modifier.weight(1f))
                MetricCard("Completed", "${metrics.completed}", Icons.Default.CheckCircle, Modifier.weight(1f))
            }
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                MetricCard("Overdue", "${metrics.overdue}", Icons.Default.EventBusy, Modifier.weight(1f))
                MetricCard("Boards", "${boards.size}", Icons.Default.Workspaces, Modifier.weight(1f))
            }
            Card(
                modifier = Modifier.fillMaxWidth(),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
            ) {
                Column(Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text("Project progress", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                    Text("${metrics.completionPercent}% of all cards are complete", color = MaterialTheme.colorScheme.onSurfaceVariant)
                    ProgressLine(metrics.completionPercent / 100f)
                }
            }
            Text("Boards", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
            if (boards.isEmpty()) {
                Text("No boards yet. Create one to start planning.", color = MaterialTheme.colorScheme.onSurfaceVariant)
            } else {
                boards.take(4).forEach { board ->
                    val columnIds = boardColumnIds.filterValues { it == board.id }.keys
                    val boardCards = cards.count { it.columnId in columnIds }
                    OutlinedButton(onClick = onOpenBoards, modifier = Modifier.fillMaxWidth()) {
                        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f)) {
                                Text(board.name, fontWeight = FontWeight.SemiBold)
                                Text("$boardCards cards", style = MaterialTheme.typography.bodySmall)
                            }
                            Icon(Icons.Default.ArrowForward, contentDescription = "Open boards")
                        }
                    }
                }
            }
            if (columns.isNotEmpty()) {
                Text("Tasks by list", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                columns.take(4).forEach { column ->
                    val count = cardsByColumn[column.id] ?: 0
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text(column.name, modifier = Modifier.weight(1f), style = MaterialTheme.typography.bodyMedium)
                        Text("$count", style = MaterialTheme.typography.labelLarge)
                    }
                    ProgressLine(if (cards.isEmpty()) 0f else count.toFloat() / cards.size)
                }
            }
            Spacer(Modifier.height(8.dp))
        }
    }
}

@Composable
private fun MetricCard(title: String, value: String, icon: androidx.compose.ui.graphics.vector.ImageVector, modifier: Modifier = Modifier) {
    Card(
        modifier = modifier,
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
    ) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
            Text(value, style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
            Text(title, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}

@Composable
private fun ProgressLine(progress: Float) {
    val trackColor = MaterialTheme.colorScheme.surfaceVariant
    val progressColor = MaterialTheme.colorScheme.primary
    Canvas(
        modifier = Modifier.fillMaxWidth().height(8.dp).background(
            trackColor,
            RoundedCornerShape(8.dp),
        ),
    ) {
        val safeProgress = progress.coerceIn(0f, 1f)
        drawLine(
            color = progressColor,
            start = Offset(0f, size.height / 2f),
            end = Offset(size.width * safeProgress, size.height / 2f),
            strokeWidth = size.height,
            cap = StrokeCap.Round,
        )
    }
}

@Composable
fun SettingsScreen(
    userName: String,
    role: String,
    darkTheme: Boolean,
    onThemeChanged: (Boolean) -> Unit,
    onSignOut: () -> Unit,
) {
    val context = LocalContext.current
    val notificationPermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { }
    val permissionGranted =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
    val notificationsEnabled =
        permissionGranted && context.getSystemService(NotificationManager::class.java).areNotificationsEnabled()

    Scaffold(topBar = { TopAppBar(title = { Text("Settings") }) }) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp).verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Card(Modifier.fillMaxWidth()) {
                Column(Modifier.padding(18.dp)) {
                    Text(userName, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
                    Text("Local demo profile · $role", color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && !permissionGranted) {
                    OutlinedButton(
                        onClick = { notificationPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS) },
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Text("Enable due-date notifications")
                    }
                } else if (notificationsEnabled) {
                    Text("Due-date notifications are enabled", style = MaterialTheme.typography.bodySmall)
                } else {
                    Text("Enable notifications in Android system settings", style = MaterialTheme.typography.bodySmall)
                }
            }
            Card(Modifier.fillMaxWidth()) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    Icon(
                        if (darkTheme) Icons.Default.DarkMode else Icons.Default.LightMode,
                        contentDescription = null,
                    )
                    Column(Modifier.weight(1f)) {
                        Text("Dark theme", fontWeight = FontWeight.SemiBold)
                        Text("Saved on this device", style = MaterialTheme.typography.bodySmall)
                    }
                    Switch(checked = darkTheme, onCheckedChange = onThemeChanged)
                }
            }
            Surface(color = MaterialTheme.colorScheme.secondaryContainer, shape = RoundedCornerShape(16.dp)) {
                Text(
                    "Your boards are stored locally on this device. Multi-device sync and secure accounts need a backend.",
                    modifier = Modifier.padding(16.dp),
                    color = MaterialTheme.colorScheme.onSecondaryContainer,
                )
            }
            Spacer(Modifier.height(4.dp))
            Button(onClick = onSignOut, modifier = Modifier.fillMaxWidth()) {
                Icon(Icons.Default.Logout, contentDescription = null)
                Spacer(Modifier.size(8.dp))
                Text("Sign out")
            }
        }
    }
}
