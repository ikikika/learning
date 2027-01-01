package com.example.taskflow

import com.example.taskflow.data.CardEntity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class TaskFlowLogicTest {
    @Test
    fun dashboardMetricsCountCompletedAndOverdueCards() {
        val now = 1_000_000L
        val cards = listOf(
            CardEntity(columnId = "todo", title = "Open", dueDate = now - 1),
            CardEntity(columnId = "done", title = "Complete", dueDate = now - 1),
            CardEntity(columnId = "todo", title = "No due date"),
        )

        val metrics = dashboardMetrics(cards, setOf("done"), now)

        assertEquals(3, metrics.total)
        assertEquals(1, metrics.completed)
        assertEquals(1, metrics.overdue)
        assertEquals(33, metrics.completionPercent)
    }

    @Test
    fun emptyDashboardHasZeroCompletion() {
        assertEquals(DashboardMetrics(0, 0, 0, 0), dashboardMetrics(emptyList(), emptySet()))
    }

    @Test
    fun overdueDateMustBeInThePast() {
        assertTrue(isDueDateOverdue(99L, now = 100L))
        assertFalse(isDueDateOverdue(100L, now = 100L))
        assertFalse(isDueDateOverdue(null, now = 100L))
    }
}
