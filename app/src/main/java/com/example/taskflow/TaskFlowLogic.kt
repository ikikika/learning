package com.example.taskflow

import com.example.taskflow.data.CardEntity

data class DashboardMetrics(
    val total: Int,
    val completed: Int,
    val overdue: Int,
    val completionPercent: Int,
)

fun dashboardMetrics(
    cards: List<CardEntity>,
    doneColumnIds: Set<String>,
    now: Long = System.currentTimeMillis(),
): DashboardMetrics {
    val completed = cards.count { it.columnId in doneColumnIds }
    val overdue = cards.count { isDueDateOverdue(it.dueDate, now) && it.columnId !in doneColumnIds }
    return DashboardMetrics(
        total = cards.size,
        completed = completed,
        overdue = overdue,
        completionPercent = if (cards.isEmpty()) 0 else completed * 100 / cards.size,
    )
}

fun isDueDateOverdue(dueDate: Long?, now: Long = System.currentTimeMillis()): Boolean =
    dueDate != null && dueDate < now
