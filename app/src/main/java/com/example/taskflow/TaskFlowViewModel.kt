package com.example.taskflow

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.example.taskflow.data.BoardEntity
import com.example.taskflow.data.CardEntity
import com.example.taskflow.data.ChecklistEntity
import com.example.taskflow.data.TaskFlowRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class Session(val name: String, val role: String)

class TaskFlowViewModel(
    private val repository: TaskFlowRepository,
    private val preferences: AppPreferences,
    private val dueDateNotifications: DueDateNotifications,
) : ViewModel() {
    val boards = repository.boards.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())
    val columns = repository.columns.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())
    val cards = repository.cards.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())
    val checklist = repository.checklist.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())
    val comments = repository.comments.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())

    private val _session = MutableStateFlow(preferences.userName()?.let { Session(it, preferences.userRole()) })
    val session: StateFlow<Session?> = _session.asStateFlow()

    private val _darkTheme = MutableStateFlow(preferences.isDarkTheme())
    val darkTheme: StateFlow<Boolean> = _darkTheme.asStateFlow()

    private val _selectedBoardId = MutableStateFlow("")
    val selectedBoardId: StateFlow<String> = _selectedBoardId.asStateFlow()

    init {
        viewModelScope.launch { repository.seedIfEmpty() }
        viewModelScope.launch {
            boards.collect { available ->
                if (available.isNotEmpty() && available.none { it.id == _selectedBoardId.value }) {
                    _selectedBoardId.value = available.first().id
                }
            }
        }
    }

    fun signIn(name: String, role: String) {
        val cleanName = name.trim().ifEmpty { "Alex Morgan" }
        preferences.saveUser(cleanName, role)
        _session.value = Session(cleanName, role)
    }

    fun signOut() {
        preferences.signOut()
        _session.value = null
    }

    fun selectBoard(boardId: String) {
        _selectedBoardId.value = boardId
    }

    fun setDarkTheme(enabled: Boolean) {
        preferences.setDarkTheme(enabled)
        _darkTheme.value = enabled
    }

    fun createBoard(name: String, description: String) {
        viewModelScope.launch { repository.createBoard(name, description) }
    }

    fun updateBoard(board: BoardEntity) {
        viewModelScope.launch { repository.updateBoard(board) }
    }

    fun deleteBoard(board: BoardEntity) {
        viewModelScope.launch {
            val columnIds = columns.value.filter { it.boardId == board.id }.map { it.id }.toSet()
            cards.value.filter { it.columnId in columnIds }.forEach { dueDateNotifications.cancel(it.id) }
            repository.deleteBoard(board.id)
        }
    }

    fun createColumn(boardId: String, name: String) {
        viewModelScope.launch { repository.createColumn(boardId, name) }
    }

    fun updateColumn(column: com.example.taskflow.data.ColumnEntity, name: String) {
        viewModelScope.launch { repository.updateColumn(column, name) }
    }

    fun deleteColumn(column: com.example.taskflow.data.ColumnEntity) {
        viewModelScope.launch {
            cards.value.filter { it.columnId == column.id }.forEach { dueDateNotifications.cancel(it.id) }
            repository.deleteColumn(column.id)
        }
    }

    fun createCard(columnId: String, title: String, description: String, assignee: String, labels: String, dueDate: Long?) {
        viewModelScope.launch {
            repository.createCard(columnId, title, description, assignee, labels, dueDate)?.let(dueDateNotifications::schedule)
        }
    }

    fun updateCard(card: CardEntity) {
        viewModelScope.launch {
            repository.updateCard(card)
            dueDateNotifications.schedule(card)
        }
    }

    fun moveCard(card: CardEntity, columnId: String) {
        viewModelScope.launch { repository.moveCard(card, columnId) }
    }

    fun deleteCard(card: CardEntity) {
        viewModelScope.launch {
            dueDateNotifications.cancel(card.id)
            repository.deleteCard(card)
        }
    }

    fun addChecklistItem(cardId: String, text: String, position: Int) {
        viewModelScope.launch { repository.addChecklistItem(cardId, text, position) }
    }

    fun toggleChecklistItem(item: ChecklistEntity) {
        viewModelScope.launch { repository.toggleChecklistItem(item) }
    }

    fun addComment(cardId: String, text: String) {
        viewModelScope.launch { repository.addComment(cardId, _session.value?.name ?: "Guest", text) }
    }
}

class TaskFlowViewModelFactory(
    private val repository: TaskFlowRepository,
    private val preferences: AppPreferences,
    private val dueDateNotifications: DueDateNotifications,
) : ViewModelProvider.Factory {
    @Suppress("UNCHECKED_CAST")
    override fun <T : ViewModel> create(modelClass: Class<T>): T {
        require(modelClass.isAssignableFrom(TaskFlowViewModel::class.java))
        return TaskFlowViewModel(repository, preferences, dueDateNotifications) as T
    }
}
