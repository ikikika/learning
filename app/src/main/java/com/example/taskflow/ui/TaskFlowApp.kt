package com.example.taskflow.ui

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.ViewKanban
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.example.taskflow.TaskFlowViewModel

private data class Destination(val route: String, val label: String)

private val destinations = listOf(
    Destination("dashboard", "Overview"),
    Destination("boards", "Boards"),
    Destination("settings", "Settings"),
)

@Composable
fun TaskFlowApp(viewModel: TaskFlowViewModel) {
    val session by viewModel.session.collectAsStateWithLifecycle()
    val boards by viewModel.boards.collectAsStateWithLifecycle()
    val columns by viewModel.columns.collectAsStateWithLifecycle()
    val cards by viewModel.cards.collectAsStateWithLifecycle()
    val checklist by viewModel.checklist.collectAsStateWithLifecycle()
    val comments by viewModel.comments.collectAsStateWithLifecycle()
    val selectedBoardId by viewModel.selectedBoardId.collectAsStateWithLifecycle()
    val darkTheme by viewModel.darkTheme.collectAsStateWithLifecycle()

    if (session == null) {
        LoginScreen(onSignIn = viewModel::signIn)
        return
    }

    val navController = rememberNavController()
    val backStackEntry by navController.currentBackStackEntryAsState()
    val currentRoute = backStackEntry?.destination?.route

    Scaffold(
        bottomBar = {
            NavigationBar {
                destinations.forEach { destination ->
                    val icon = when (destination.route) {
                        "dashboard" -> Icons.Default.Home
                        "boards" -> Icons.Default.ViewKanban
                        else -> Icons.Default.Settings
                    }
                    NavigationBarItem(
                        selected = currentRoute == destination.route,
                        onClick = {
                            navController.navigate(destination.route) {
                                popUpTo(navController.graph.findStartDestination().id) { saveState = true }
                                launchSingleTop = true
                                restoreState = true
                            }
                        },
                        icon = { Icon(icon, contentDescription = destination.label) },
                        label = { Text(destination.label) },
                    )
                }
            }
        },
    ) { padding ->
        NavHost(
            navController = navController,
            startDestination = "dashboard",
            modifier = Modifier.padding(padding),
        ) {
            composable("dashboard") {
                DashboardScreen(
                    userName = session.name,
                    boards = boards,
                    columns = columns,
                    cards = cards,
                    onOpenBoards = { navController.navigate("boards") },
                )
            }
            composable("boards") {
                BoardScreen(
                    userRole = session.role,
                    boards = boards,
                    columns = columns,
                    cards = cards,
                    checklist = checklist,
                    comments = comments,
                    selectedBoardId = selectedBoardId,
                    onSelectBoard = viewModel::selectBoard,
                    onCreateBoard = viewModel::createBoard,
                    onUpdateBoard = viewModel::updateBoard,
                    onDeleteBoard = viewModel::deleteBoard,
                    onCreateColumn = viewModel::createColumn,
                    onUpdateColumn = viewModel::updateColumn,
                    onDeleteColumn = viewModel::deleteColumn,
                    onCreateCard = viewModel::createCard,
                    onUpdateCard = viewModel::updateCard,
                    onMoveCard = viewModel::moveCard,
                    onDeleteCard = viewModel::deleteCard,
                    onAddChecklistItem = viewModel::addChecklistItem,
                    onToggleChecklistItem = viewModel::toggleChecklistItem,
                    onAddComment = viewModel::addComment,
                )
            }
            composable("settings") {
                SettingsScreen(
                    userName = session.name,
                    role = session.role,
                    darkTheme = darkTheme,
                    onThemeChanged = viewModel::setDarkTheme,
                    onSignOut = viewModel::signOut,
                )
            }
        }
    }
}
