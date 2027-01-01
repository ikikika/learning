@file:OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)

package com.example.taskflow.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.gestures.detectDragGesturesAfterLongPress
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.LayoutCoordinates
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.taskflow.data.BoardEntity
import com.example.taskflow.data.CardEntity
import com.example.taskflow.data.ChecklistEntity
import com.example.taskflow.data.ColumnEntity
import com.example.taskflow.data.CommentEntity

@Composable
fun BoardScreen(
    userRole: String,
    boards: List<BoardEntity>,
    columns: List<ColumnEntity>,
    cards: List<CardEntity>,
    checklist: List<ChecklistEntity>,
    comments: List<CommentEntity>,
    selectedBoardId: String,
    onSelectBoard: (String) -> Unit,
    onCreateBoard: (String, String) -> Unit,
    onUpdateBoard: (BoardEntity) -> Unit,
    onDeleteBoard: (BoardEntity) -> Unit,
    onCreateColumn: (String, String) -> Unit,
    onUpdateColumn: (ColumnEntity, String) -> Unit,
    onDeleteColumn: (ColumnEntity) -> Unit,
    onCreateCard: (String, String, String, String, String, Long?) -> Unit,
    onUpdateCard: (CardEntity) -> Unit,
    onMoveCard: (CardEntity, String) -> Unit,
    onDeleteCard: (CardEntity) -> Unit,
    onAddChecklistItem: (String, String, Int) -> Unit,
    onToggleChecklistItem: (ChecklistEntity) -> Unit,
    onAddComment: (String, String) -> Unit,
) {
    val selectedBoard = boards.firstOrNull { it.id == selectedBoardId }
    val boardColumns = columns.filter { it.boardId == selectedBoard?.id }.sortedBy { it.position }
    val canEdit = userRole != "Viewer"
    var search by rememberSaveable { mutableStateOf("") }
    var showBoardDialog by rememberSaveable { mutableStateOf(false) }
    var boardToEdit by remember { mutableStateOf<BoardEntity?>(null) }
    var showColumnDialog by rememberSaveable { mutableStateOf(false) }
    var columnToEdit by remember { mutableStateOf<ColumnEntity?>(null) }
    var columnToDelete by remember { mutableStateOf<ColumnEntity?>(null) }
    var cardEditor by remember { mutableStateOf<CardEntity?>(null) }
    var cardColumnForNew by rememberSaveable { mutableStateOf<String?>(null) }
    var selectedCard by remember { mutableStateOf<CardEntity?>(null) }
    var confirmDeleteBoard by rememberSaveable { mutableStateOf(false) }
    var draggingCardId by remember { mutableStateOf<String?>(null) }
    val columnBounds = remember { mutableStateMapOf<String, Rect>() }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(selectedBoard?.name ?: "Boards") },
                actions = {
                    if (userRole == "Admin" && selectedBoard != null) {
                        IconButton(onClick = { boardToEdit = selectedBoard }) {
                            Icon(Icons.Default.Edit, contentDescription = "Edit board")
                        }
                        IconButton(onClick = { confirmDeleteBoard = true }) {
                            Icon(Icons.Default.DeleteOutline, contentDescription = "Delete board")
                        }
                    }
                    if (userRole == "Admin") {
                        IconButton(onClick = { showBoardDialog = true }) {
                            Icon(Icons.Default.Add, contentDescription = "Create board")
                        }
                    }
                },
            )
        },
        floatingActionButton = {
            if (userRole == "Admin" && selectedBoard != null) {
                androidx.compose.material3.FloatingActionButton(onClick = { showColumnDialog = true }) {
                    Icon(Icons.Default.Add, contentDescription = "Add list")
                }
            }
        },
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(top = 8.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            if (boards.isNotEmpty()) {
                Row(
                    modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()).padding(horizontal = 12.dp),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    boards.forEach { board ->
                        FilterChip(
                            selected = board.id == selectedBoard?.id,
                            onClick = { onSelectBoard(board.id) },
                            label = { Text(board.name) },
                        )
                    }
                }
            } else {
                Text("Create a board to get started.", modifier = Modifier.padding(16.dp))
            }
            if (selectedBoard != null) {
                if (draggingCardId != null) {
                    Text("Release the card over a list to move it.", modifier = Modifier.padding(horizontal = 16.dp), style = MaterialTheme.typography.bodySmall)
                }
                OutlinedTextField(
                    value = search,
                    onValueChange = { search = it },
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 12.dp),
                    label = { Text("Search cards") },
                    singleLine = true,
                )
                if (boardColumns.isEmpty() && userRole == "Admin") {
                    OutlinedButton(
                        onClick = { showColumnDialog = true },
                        modifier = Modifier.padding(horizontal = 12.dp),
                    ) {
                        Text("Add your first list")
                    }
                } else {
                    LazyRow(
                        modifier = Modifier.fillMaxSize(),
                        horizontalArrangement = Arrangement.spacedBy(12.dp),
                    ) {
                        items(boardColumns, key = { it.id }) { column ->
                            val columnCards = cards
                                .filter { it.columnId == column.id }
                                .filter { search.isBlank() || it.title.contains(search, ignoreCase = true) || it.labels.contains(search, ignoreCase = true) }
                                .sortedBy { it.position }
                            Column(
                                modifier = Modifier
                                    .width(284.dp)
                                    .fillMaxHeight()
                                    .padding(start = 8.dp, bottom = 10.dp)
                                    .onGloballyPositioned { columnBounds[column.id] = it.boundsInRoot() },
                                verticalArrangement = Arrangement.spacedBy(8.dp),
                            ) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text(column.name, modifier = Modifier.weight(1f), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                                    Text("${columnCards.size}", color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    if (userRole == "Admin") {
                                        ColumnActions(
                                            onRename = { columnToEdit = column },
                                            onDelete = { columnToDelete = column },
                                        )
                                    }
                                }
                                LazyColumn(
                                    modifier = Modifier.weight(1f),
                                    verticalArrangement = Arrangement.spacedBy(8.dp),
                                ) {
                                    items(columnCards, key = { it.id }) { card ->
                                        TaskCard(
                                            card = card,
                                            canEdit = canEdit,
                                            dragging = draggingCardId == card.id,
                                            onOpen = { selectedCard = card },
                                            onDragStart = { draggingCardId = card.id },
                                            onDragEnd = { position ->
                                                val destination = boardColumns.firstOrNull { columnBounds[it.id]?.contains(position) == true }
                                                if (destination != null && destination.id != card.columnId) onMoveCard(card, destination.id)
                                                draggingCardId = null
                                            },
                                        )
                                    }
                                }
                                if (canEdit) {
                                    OutlinedButton(
                                        onClick = {
                                            cardColumnForNew = column.id
                                            cardEditor = null
                                        },
                                        modifier = Modifier.fillMaxWidth(),
                                    ) {
                                        Icon(Icons.Default.Add, contentDescription = null)
                                        Text(" Add a card")
                                    }
                                }
                            }
                        }
                    }
                }
            } else if (boards.isEmpty() && userRole == "Admin") {
                Button(onClick = { showBoardDialog = true }, modifier = Modifier.padding(horizontal = 16.dp)) {
                    Text("Create board")
                }
            }
        }
    }

    if (showBoardDialog) {
        BoardEditorDialog(onDismiss = { showBoardDialog = false }, onCreate = { name, description ->
            onCreateBoard(name, description)
            showBoardDialog = false
        })
    }
    boardToEdit?.let { board ->
        BoardEditorDialog(
            initialBoard = board,
            onDismiss = { boardToEdit = null },
            onCreate = { name, description ->
                onUpdateBoard(board.copy(name = name, description = description))
                boardToEdit = null
            },
        )
    }
    if (showColumnDialog && selectedBoard != null) {
        NameEditorDialog(
            title = "Add list",
            label = "List name",
            onDismiss = { showColumnDialog = false },
            onSave = {
                onCreateColumn(selectedBoard.id, it)
                showColumnDialog = false
            },
        )
    }
    columnToEdit?.let { column ->
        NameEditorDialog(
            title = "Rename list",
            label = "List name",
            initialValue = column.name,
            onDismiss = { columnToEdit = null },
            onSave = {
                onUpdateColumn(column, it)
                columnToEdit = null
            },
        )
    }
    columnToDelete?.let { column ->
        AlertDialog(
            onDismissRequest = { columnToDelete = null },
            title = { Text("Delete ${column.name}?") },
            text = { Text("This also removes all cards, checklist items, and comments in the list.") },
            confirmButton = {
                TextButton(onClick = {
                    onDeleteColumn(column)
                    columnToDelete = null
                }) { Text("Delete") }
            },
            dismissButton = { TextButton(onClick = { columnToDelete = null }) { Text("Cancel") } },
        )
    }
    if (cardColumnForNew != null) {
        CardEditorDialog(
            initialCard = null,
            onDismiss = { cardColumnForNew = null },
            onSave = { title, description, assignee, labels, dueDate ->
                onCreateCard(cardColumnForNew.orEmpty(), title, description, assignee, labels, dueDate)
                cardColumnForNew = null
            },
        )
    }
    if (cardEditor != null) {
        CardEditorDialog(
            initialCard = cardEditor,
            onDismiss = { cardEditor = null },
            onSave = { title, description, assignee, labels, dueDate ->
                cardEditor?.let { onUpdateCard(it.copy(title = title, description = description, assignee = assignee, labels = labels, dueDate = dueDate)) }
                cardEditor = null
            },
        )
    }
    selectedCard?.let { card ->
        CardDetailsDialog(
            card = card,
            columns = boardColumns,
            checklist = checklist.filter { it.cardId == card.id },
            comments = comments.filter { it.cardId == card.id }.sortedBy { it.createdAt },
            canEdit = canEdit,
            onDismiss = { selectedCard = null },
            onEdit = {
                selectedCard = null
                cardEditor = card
            },
            onMove = { columnId -> onMoveCard(card, columnId); selectedCard = null },
            onDelete = { onDeleteCard(card); selectedCard = null },
            onAddChecklistItem = { text -> onAddChecklistItem(card.id, text, checklist.count { it.cardId == card.id }) },
            onToggleChecklistItem = onToggleChecklistItem,
            onAddComment = { text -> onAddComment(card.id, text) },
        )
    }
    if (confirmDeleteBoard && selectedBoard != null) {
        AlertDialog(
            onDismissRequest = { confirmDeleteBoard = false },
            title = { Text("Delete ${selectedBoard.name}?") },
            text = { Text("This permanently removes the board and its cards from this device.") },
            confirmButton = {
                TextButton(onClick = {
                    onDeleteBoard(selectedBoard)
                    confirmDeleteBoard = false
                }) { Text("Delete") }
            },
            dismissButton = { TextButton(onClick = { confirmDeleteBoard = false }) { Text("Cancel") } },
        )
    }
}

@Composable
private fun ColumnActions(onRename: () -> Unit, onDelete: () -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    Box {
        IconButton(onClick = { expanded = true }) {
            Icon(Icons.Default.MoreVert, contentDescription = "List actions")
        }
        androidx.compose.material3.DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            androidx.compose.material3.DropdownMenuItem(
                text = { Text("Rename") },
                onClick = { expanded = false; onRename() },
            )
            androidx.compose.material3.DropdownMenuItem(
                text = { Text("Delete") },
                onClick = { expanded = false; onDelete() },
            )
        }
    }
}

@Composable
private fun TaskCard(
    card: CardEntity,
    canEdit: Boolean,
    dragging: Boolean,
    onOpen: () -> Unit,
    onDragStart: () -> Unit,
    onDragEnd: (Offset) -> Unit,
) {
    var coordinates by remember { mutableStateOf<LayoutCoordinates?>(null) }
    val dragModifier = if (canEdit) {
        Modifier.pointerInput(card.id) {
            var lastPosition = Offset.Zero
            detectDragGesturesAfterLongPress(
                onDragStart = { offset ->
                    onDragStart()
                    lastPosition = coordinates?.localToRoot(offset) ?: offset
                },
                onDragEnd = { onDragEnd(lastPosition) },
                onDragCancel = { onDragEnd(Offset.Unspecified) },
                onDrag = { change, _ ->
                    lastPosition = coordinates?.localToRoot(change.position) ?: change.position
                    change.consume()
                },
            )
        }
    } else {
        Modifier
    }
    Card(
        onClick = onOpen,
        modifier = Modifier
            .fillMaxWidth()
            .onGloballyPositioned { coordinates = it }
            .then(dragModifier),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
        colors = CardDefaults.cardColors(
            containerColor = if (dragging) MaterialTheme.colorScheme.secondaryContainer else MaterialTheme.colorScheme.surface,
        ),
    ) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(card.title, fontWeight = FontWeight.SemiBold)
            if (card.description.isNotBlank()) {
                Text(card.description, maxLines = 2, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            if (card.labels.isNotBlank()) {
                Text(card.labels.replace(",", "  ·  "), style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.primary)
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(card.assignee.ifBlank { "Unassigned" }, style = MaterialTheme.typography.labelSmall, modifier = Modifier.weight(1f))
                card.dueDate?.let { Text(android.text.format.DateFormat.getMediumDateFormat(androidx.compose.ui.platform.LocalContext.current).format(it), style = MaterialTheme.typography.labelSmall) }
                if (canEdit) {
                    IconButton(onClick = onOpen) {
                        Icon(Icons.Default.MoreVert, contentDescription = "Card actions")
                    }
                }
            }
        }
    }
}
