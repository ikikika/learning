@file:OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)

package com.example.taskflow.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.taskflow.data.CardEntity
import com.example.taskflow.data.ChecklistEntity
import com.example.taskflow.data.ColumnEntity
import com.example.taskflow.data.CommentEntity
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.time.Instant
import java.time.format.DateTimeParseException

@Composable
fun BoardEditorDialog(
    initialBoard: com.example.taskflow.data.BoardEntity? = null,
    onDismiss: () -> Unit,
    onCreate: (String, String) -> Unit,
) {
    var name by rememberSaveable(initialBoard?.id) { mutableStateOf(initialBoard?.name.orEmpty()) }
    var description by rememberSaveable(initialBoard?.id) { mutableStateOf(initialBoard?.description.orEmpty()) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(if (initialBoard == null) "Create board" else "Edit board") },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                OutlinedTextField(name, { name = it }, label = { Text("Board name") }, singleLine = true)
                OutlinedTextField(description, { description = it }, label = { Text("Description") })
            }
        },
        confirmButton = { TextButton(enabled = name.isNotBlank(), onClick = { onCreate(name, description) }) { Text(if (initialBoard == null) "Create" else "Save") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } },
    )
}

@Composable
fun NameEditorDialog(
    title: String,
    label: String,
    initialValue: String = "",
    onDismiss: () -> Unit,
    onSave: (String) -> Unit,
) {
    var value by rememberSaveable(title, initialValue) { mutableStateOf(initialValue) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title) },
        text = { OutlinedTextField(value, { value = it }, label = { Text(label) }, singleLine = true) },
        confirmButton = { TextButton(enabled = value.isNotBlank(), onClick = { onSave(value) }) { Text("Save") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } },
    )
}

@Composable
fun CardEditorDialog(
    initialCard: CardEntity?,
    onDismiss: () -> Unit,
    onSave: (title: String, description: String, assignee: String, labels: String, dueDate: Long?) -> Unit,
) {
    var title by rememberSaveable(initialCard?.id) { mutableStateOf(initialCard?.title.orEmpty()) }
    var description by rememberSaveable(initialCard?.id) { mutableStateOf(initialCard?.description.orEmpty()) }
    var assignee by rememberSaveable(initialCard?.id) { mutableStateOf(initialCard?.assignee.orEmpty()) }
    var labels by rememberSaveable(initialCard?.id) { mutableStateOf(initialCard?.labels.orEmpty()) }
    var dueDateText by rememberSaveable(initialCard?.id) {
        mutableStateOf(
            initialCard?.dueDate?.let {
                Instant.ofEpochMilli(it).atZone(ZoneId.systemDefault()).toLocalDate().toString()
            }.orEmpty(),
        )
    }
    var dateError by rememberSaveable { mutableStateOf(false) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(if (initialCard == null) "New card" else "Edit card") },
        text = {
            Column(
                modifier = Modifier.heightIn(max = 500.dp).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                OutlinedTextField(title, { title = it }, label = { Text("Title") }, singleLine = true)
                OutlinedTextField(description, { description = it }, label = { Text("Description") }, minLines = 2)
                OutlinedTextField(assignee, { assignee = it }, label = { Text("Assignee") }, singleLine = true)
                OutlinedTextField(labels, { labels = it }, label = { Text("Labels (comma-separated)") }, singleLine = true)
                OutlinedTextField(
                    value = dueDateText,
                    onValueChange = { dueDateText = it; dateError = false },
                    label = { Text("Due date (YYYY-MM-DD, optional)") },
                    singleLine = true,
                    isError = dateError,
                )
                if (dateError) {
                    Text("Enter a valid date such as 2026-12-31.", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                }
            }
        },
        confirmButton = {
            TextButton(enabled = title.isNotBlank(), onClick = {
                val date = parseDueDate(dueDateText)
                if (dueDateText.isNotBlank() && date == null) {
                    dateError = true
                } else {
                    onSave(title.trim(), description.trim(), assignee.trim(), labels, date)
                }
            }) { Text("Save") }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } },
    )
}

@Composable
fun CardDetailsDialog(
    card: CardEntity,
    columns: List<ColumnEntity>,
    checklist: List<ChecklistEntity>,
    comments: List<CommentEntity>,
    canEdit: Boolean,
    onDismiss: () -> Unit,
    onEdit: () -> Unit,
    onMove: (String) -> Unit,
    onDelete: () -> Unit,
    onAddChecklistItem: (String) -> Unit,
    onToggleChecklistItem: (ChecklistEntity) -> Unit,
    onAddComment: (String) -> Unit,
) {
    var checklistText by rememberSaveable(card.id) { mutableStateOf("") }
    var commentText by rememberSaveable(card.id) { mutableStateOf("") }
    var moveMenuExpanded by remember { mutableStateOf(false) }
    var deleteConfirmation by rememberSaveable(card.id) { mutableStateOf(false) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(card.title) },
        text = {
            Column(
                modifier = Modifier.heightIn(max = 540.dp).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                if (card.description.isNotBlank()) Text(card.description)
                if (card.assignee.isNotBlank()) Text("Assigned to ${card.assignee}", style = MaterialTheme.typography.bodySmall)
                if (card.labels.isNotBlank()) Text(card.labels.replace(",", " · "), color = MaterialTheme.colorScheme.primary)
                card.dueDate?.let {
                    Text("Due ${java.text.DateFormat.getDateInstance().format(java.util.Date(it))}", style = MaterialTheme.typography.bodySmall)
                }

                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (canEdit) {
                        OutlinedButton(onClick = onEdit) { Text("Edit") }
                        Column {
                            OutlinedButton(onClick = { moveMenuExpanded = true }) { Text("Move") }
                            DropdownMenu(expanded = moveMenuExpanded, onDismissRequest = { moveMenuExpanded = false }) {
                                columns.filter { it.id != card.columnId }.forEach { column ->
                                    DropdownMenuItem(
                                        text = { Text(column.name) },
                                        onClick = { moveMenuExpanded = false; onMove(column.id) },
                                    )
                                }
                            }
                        }
                    }
                    if (canEdit) TextButton(onClick = { deleteConfirmation = true }) { Text("Delete") }
                }

                Text("Checklist", style = MaterialTheme.typography.titleSmall)
                if (checklist.isEmpty()) Text("Nothing to check off yet.", style = MaterialTheme.typography.bodySmall)
                checklist.sortedBy { it.position }.forEach { item ->
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Checkbox(checked = item.isDone, onCheckedChange = { if (canEdit) onToggleChecklistItem(item) }, enabled = canEdit)
                        Text(item.text, style = MaterialTheme.typography.bodyMedium)
                    }
                }
                if (canEdit) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        OutlinedTextField(
                            value = checklistText,
                            onValueChange = { checklistText = it },
                            modifier = Modifier.weight(1f),
                            label = { Text("Checklist item") },
                            singleLine = true,
                        )
                        TextButton(enabled = checklistText.isNotBlank(), onClick = {
                            onAddChecklistItem(checklistText)
                            checklistText = ""
                        }) { Text("Add") }
                    }
                }

                Text("Comments", style = MaterialTheme.typography.titleSmall)
                if (comments.isEmpty()) Text("Be the first to add a comment.", style = MaterialTheme.typography.bodySmall)
                comments.forEach { comment ->
                    Column {
                        Text(comment.author, style = MaterialTheme.typography.labelLarge)
                        Text(comment.text)
                        Text(
                            java.text.DateFormat.getDateTimeInstance(java.text.DateFormat.SHORT, java.text.DateFormat.SHORT)
                                .format(java.util.Date(comment.createdAt)),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }
                }
                if (canEdit) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        OutlinedTextField(
                            value = commentText,
                            onValueChange = { commentText = it },
                            modifier = Modifier.weight(1f),
                            label = { Text("Add a comment") },
                            singleLine = true,
                        )
                        TextButton(enabled = commentText.isNotBlank(), onClick = {
                            onAddComment(commentText)
                            commentText = ""
                        }) { Text("Post") }
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Close") } },
    )

    if (deleteConfirmation) {
        AlertDialog(
            onDismissRequest = { deleteConfirmation = false },
            title = { Text("Delete card?") },
            text = { Text("This card, its checklist, and comments will be removed.") },
            confirmButton = { TextButton(onClick = { deleteConfirmation = false; onDelete() }) { Text("Delete") } },
            dismissButton = { TextButton(onClick = { deleteConfirmation = false }) { Text("Cancel") } },
        )
    }
}

private fun parseDueDate(value: String): Long? {
    if (value.isBlank()) return null
    return try {
        LocalDate.parse(value)
            .atTime(LocalTime.MAX)
            .atZone(ZoneId.systemDefault())
            .toInstant()
            .toEpochMilli()
    } catch (_: DateTimeParseException) {
        null
    }
}
