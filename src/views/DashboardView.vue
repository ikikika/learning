<script setup lang="ts">
import { computed, ref } from 'vue'
import { useBoardsStore } from '@/stores/boards'

const boards = useBoardsStore()
const range = ref('Last 30 days')
const cards = computed(() => boards.allCards)
const doneCards = computed(() => {
  const ids = new Set<string>()
  boards.boards.forEach((board) => board.lists.filter((list) => list.title.toLowerCase().includes('done') || list.title.toLowerCase().includes('complete')).forEach((list) => list.cards.forEach((card) => ids.add(card.id))))
  return ids.size
})
const progressCards = computed(() => cards.value.length - doneCards.value)

const perUser = computed(() => boards.users.map((user) => ({
  name: user.name,
  count: cards.value.filter((card) => card.assigneeId === user.id).length,
})))

const weekly = [18, 15, 13, 11, 9, 7, 5]
const status = [
  { name: 'To do', count: cards.value.filter((card) => card.labelIds.includes('l3')).length + 3, color: '#94a3b8' },
  { name: 'In progress', count: progressCards.value, color: '#6366f1' },
  { name: 'Done', count: doneCards.value, color: '#22c55e' },
]
</script>

<template>
  <v-container fluid class="page-container">
    <div class="page-heading">
      <div><h1>Dashboard</h1><p class="muted">Overview of your team's progress</p></div>
      <v-select v-model="range" :items="['Last 7 days', 'Last 30 days', 'Last 90 days']" density="compact" variant="outlined" hide-details class="range-select" />
    </div>

    <v-row>
      <v-col cols="6" md="3"><v-card class="metric-card" border elevation="0"><v-card-text><v-icon color="primary" size="28">mdi-format-list-checkbox</v-icon><h2>{{ cards.length }}</h2><p>Total tasks</p></v-card-text></v-card></v-col>
      <v-col cols="6" md="3"><v-card class="metric-card" border elevation="0"><v-card-text><v-icon color="warning" size="28">mdi-progress-clock</v-icon><h2>{{ progressCards }}</h2><p>In progress</p></v-card-text></v-card></v-col>
      <v-col cols="6" md="3"><v-card class="metric-card" border elevation="0"><v-card-text><v-icon color="success" size="28">mdi-check-circle-outline</v-icon><h2>{{ doneCards }}</h2><p>Completed</p></v-card-text></v-card></v-col>
      <v-col cols="6" md="3"><v-card class="metric-card" border elevation="0"><v-card-text><v-icon color="error" size="28">mdi-calendar-alert</v-icon><h2>{{ boards.overdueCards.length }}</h2><p>Overdue</p></v-card-text></v-card></v-col>
    </v-row>

    <v-row class="mt-2">
      <v-col cols="12" lg="8">
        <v-card border elevation="0" class="chart-card">
          <v-card-title>Burndown</v-card-title>
          <v-card-text>
            <div class="line-chart" aria-label="Burndown chart">
              <div v-for="(value, index) in weekly" :key="index" class="line-bar"><span :style="{ height: value * 6 + 'px' }"></span><small>{{ ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][index] }}</small></div>
            </div>
          </v-card-text>
        </v-card>
      </v-col>
      <v-col cols="12" lg="4">
        <v-card border elevation="0" class="chart-card">
          <v-card-title>Status</v-card-title>
          <v-card-text>
            <div v-for="item in status" :key="item.name" class="status-row"><span><i :style="{ background: item.color }"></i>{{ item.name }}</span><strong>{{ item.count }}</strong></div>
            <div class="stacked-bar"><span v-for="item in status" :key="item.name" :style="{ width: Math.max(12, item.count / Math.max(cards.length, 1) * 100) + '%', background: item.color }"></span></div>
          </v-card-text>
        </v-card>
      </v-col>
      <v-col cols="12" md="6">
        <v-card border elevation="0" class="chart-card"><v-card-title>Tasks per user</v-card-title><v-card-text><div v-for="item in perUser" :key="item.name" class="user-bar"><span>{{ item.name }}</span><div><i :style="{ width: (item.count / Math.max(cards.length, 1) * 100) + '%' }"></i></div><strong>{{ item.count }}</strong></div></v-card-text></v-card>
      </v-col>
      <v-col cols="12" md="6">
        <v-card border elevation="0" class="chart-card"><v-card-title>Overdue tasks</v-card-title><v-card-text><v-list density="compact"><v-list-item v-for="card in boards.overdueCards" :key="card.id" :title="card.title" :subtitle="card.dueDate" prepend-icon="mdi-alert-circle-outline" /></v-list></v-card-text></v-card>
      </v-col>
    </v-row>
  </v-container>
</template>
