package com.example.taskflow.data

import kotlinx.coroutines.flow.Flow

class TaskFlowRepository(private val dao: TaskFlowDao) {
    val boards: Flow<List<BoardEntity>> = dao.observeBoards()
    val columns: Flow<List<ColumnEntity>> = dao.observeColumns()
    val cards: Flow<List<CardEntity>> = dao.observeCards()
    val checklist: Flow<List<ChecklistEntity>> = dao.observeChecklist()
    val comments: Flow<List<CommentEntity>> = dao.observeComments()

    suspend fun seedIfEmpty() {
        if (dao.boardCount() > 0) return
        val board = BoardEntity(name = "Product launch", description = "A sample project board")
        dao.putBoard(board)
        val ideas = ColumnEntity(boardId = board.id, name = "Ideas", position = 0)
        val progress = ColumnEntity(boardId = board.id, name = "In progress", position = 1)
        val done = ColumnEntity(boardId = board.id, name = "Done", position = 2)
        for (column in listOf(ideas, progress, done)) {
            dao.putColumn(column)
        }
        dao.putCard(
            CardEntity(
                columnId = ideas.id,
                title = "Map the first-run experience",
                description = "Make the most important actions easy to discover.",
                assignee = "Alex",
                labels = "Design,Priority",
                position = 0,
            ),
        )
        dao.putCard(
            CardEntity(
                columnId = progress.id,
                title = "Build the board screen",
                description = "Keep it usable on a phone-sized display.",
                assignee = "Sam",
                labels = "Android",
                position = 0,
            ),
        )
        dao.putCard(
            CardEntity(
                columnId = done.id,
                title = "Create the project",
                description = "Kotlin and Jetpack Compose are ready.",
                assignee = "Alex",
                labels = "Setup",
                position = 0,
            ),
        )
    }

    suspend fun createBoard(name: String, description: String) {
        val cleanName = name.trim()
        if (cleanName.isEmpty()) return
        val board = BoardEntity(name = cleanName, description = description.trim())
        dao.putBoard(board)
        listOf("To do", "In progress", "Done").forEachIndexed { index, title ->
            dao.putColumn(ColumnEntity(boardId = board.id, name = title, position = index))
        }
    }

    suspend fun updateBoard(board: BoardEntity) = dao.putBoard(board.copy(name = board.name.trim(), description = board.description.trim()))

    suspend fun deleteBoard(boardId: String) {
        dao.columnsForBoard(boardId).forEach { column ->
            dao.cardsForColumn(column.id).forEach { card ->
                dao.deleteChecklistForCard(card.id)
                dao.deleteCommentsForCard(card.id)
                dao.deleteCard(card.id)
            }
            dao.deleteColumn(column.id)
        }
        dao.deleteBoard(boardId)
    }

    suspend fun createColumn(boardId: String, name: String) {
        val cleanName = name.trim()
        if (cleanName.isEmpty()) return
        dao.putColumn(ColumnEntity(boardId = boardId, name = cleanName, position = dao.columnCount(boardId)))
    }

    suspend fun updateColumn(column: ColumnEntity, name: String) {
        val cleanName = name.trim()
        if (cleanName.isNotEmpty()) dao.putColumn(column.copy(name = cleanName))
    }

    suspend fun deleteColumn(columnId: String) {
        val column = dao.columnById(columnId)
        dao.cardsForColumn(columnId).forEach { card ->
            dao.deleteChecklistForCard(card.id)
            dao.deleteCommentsForCard(card.id)
            dao.deleteCard(card.id)
        }
        dao.deleteColumn(columnId)
        column?.let { normalizeBoardColumns(it.boardId) }
    }

    suspend fun createCard(columnId: String, title: String, description: String, assignee: String, labels: String, dueDate: Long?): CardEntity? {
        val cleanTitle = title.trim()
        if (cleanTitle.isEmpty()) return null
        val card = CardEntity(
            columnId = columnId,
            title = cleanTitle,
            description = description.trim(),
            assignee = assignee.trim(),
            labels = labels.split(",").map { it.trim() }.filter { it.isNotEmpty() }.distinct().joinToString(","),
            dueDate = dueDate,
            position = dao.cardCount(columnId),
        )
        dao.putCard(card)
        return card
    }

    suspend fun updateCard(card: CardEntity) = dao.putCard(card)
    suspend fun moveCard(card: CardEntity, columnId: String) {
        if (card.columnId == columnId) return
        dao.putCard(card.copy(columnId = columnId, position = dao.cardCount(columnId)))
        normalizeColumn(card.columnId)
    }

    suspend fun deleteCard(card: CardEntity) {
        dao.deleteChecklistForCard(card.id)
        dao.deleteCommentsForCard(card.id)
        dao.deleteCard(card.id)
        normalizeColumn(card.columnId)
    }

    suspend fun addChecklistItem(cardId: String, text: String, position: Int) {
        if (text.isNotBlank()) dao.putChecklistItem(ChecklistEntity(cardId = cardId, text = text.trim(), position = position))
    }

    suspend fun toggleChecklistItem(item: ChecklistEntity) = dao.putChecklistItem(item.copy(isDone = !item.isDone))
    suspend fun addComment(cardId: String, author: String, text: String) {
        if (text.isNotBlank()) dao.putComment(CommentEntity(cardId = cardId, author = author, text = text.trim()))
    }

    private suspend fun normalizeColumn(columnId: String) {
        dao.cardsForColumn(columnId).forEachIndexed { index, card ->
            if (card.position != index) dao.putCard(card.copy(position = index))
        }

        private suspend fun normalizeBoardColumns(boardId: String) {
            dao.columnsForBoard(boardId).forEachIndexed { index, column ->
                if (column.position != index) dao.putColumn(column.copy(position = index))
            }
        }
    }
}
