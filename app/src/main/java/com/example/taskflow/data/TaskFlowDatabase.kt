package com.example.taskflow.data

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import kotlinx.coroutines.flow.Flow
import java.util.UUID

@Entity(tableName = "boards")
data class BoardEntity(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val name: String,
    val description: String = "",
    val createdAt: Long = System.currentTimeMillis(),
)

@Entity(tableName = "board_columns")
data class ColumnEntity(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val boardId: String,
    val name: String,
    val position: Int,
)

@Entity(tableName = "cards")
data class CardEntity(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val columnId: String,
    val title: String,
    val description: String = "",
    val assignee: String = "",
    val dueDate: Long? = null,
    val labels: String = "",
    val position: Int = 0,
)

@Entity(tableName = "checklist_items")
data class ChecklistEntity(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val cardId: String,
    val text: String,
    val isDone: Boolean = false,
    val position: Int = 0,
)

@Entity(tableName = "comments")
data class CommentEntity(
    @PrimaryKey val id: String = UUID.randomUUID().toString(),
    val cardId: String,
    val author: String,
    val text: String,
    val createdAt: Long = System.currentTimeMillis(),
)

@Dao
interface TaskFlowDao {
    @Query("SELECT * FROM boards ORDER BY createdAt")
    fun observeBoards(): Flow<List<BoardEntity>>

    @Query("SELECT * FROM board_columns ORDER BY position")
    fun observeColumns(): Flow<List<ColumnEntity>>

    @Query("SELECT * FROM cards ORDER BY position")
    fun observeCards(): Flow<List<CardEntity>>

    @Query("SELECT * FROM checklist_items ORDER BY position")
    fun observeChecklist(): Flow<List<ChecklistEntity>>

    @Query("SELECT * FROM comments ORDER BY createdAt")
    fun observeComments(): Flow<List<CommentEntity>>

    @Query("SELECT COUNT(*) FROM boards")
    suspend fun boardCount(): Int

    @Query("SELECT COUNT(*) FROM cards WHERE columnId = :columnId")
    suspend fun cardCount(columnId: String): Int

    @Query("SELECT COUNT(*) FROM board_columns WHERE boardId = :boardId")
    suspend fun columnCount(boardId: String): Int

    @Query("SELECT * FROM board_columns WHERE boardId = :boardId ORDER BY position")
    suspend fun columnsForBoard(boardId: String): List<ColumnEntity>

    @Query("SELECT * FROM board_columns WHERE id = :columnId LIMIT 1")
    suspend fun columnById(columnId: String): ColumnEntity?

    @Query("SELECT * FROM cards WHERE columnId = :columnId ORDER BY position")
    suspend fun cardsForColumn(columnId: String): List<CardEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun putBoard(board: BoardEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun putColumn(column: ColumnEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun putCard(card: CardEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun putChecklistItem(item: ChecklistEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun putComment(comment: CommentEntity)

    @Query("DELETE FROM boards WHERE id = :id")
    suspend fun deleteBoard(id: String)

    @Query("DELETE FROM checklist_items WHERE cardId = :cardId")
    suspend fun deleteChecklistForCard(cardId: String)

    @Query("DELETE FROM comments WHERE cardId = :cardId")
    suspend fun deleteCommentsForCard(cardId: String)

    @Query("DELETE FROM cards WHERE id = :id")
    suspend fun deleteCard(id: String)

    @Query("DELETE FROM board_columns WHERE id = :id")
    suspend fun deleteColumn(id: String)

}

@Database(
    entities = [BoardEntity::class, ColumnEntity::class, CardEntity::class, ChecklistEntity::class, CommentEntity::class],
    version = 1,
    exportSchema = false,
)
abstract class TaskFlowDatabase : RoomDatabase() {
    abstract fun taskFlowDao(): TaskFlowDao

    companion object {
        fun create(context: Context): TaskFlowDatabase =
            Room.databaseBuilder(context, TaskFlowDatabase::class.java, "taskflow.db").build()
    }
}

