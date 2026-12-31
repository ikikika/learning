<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { VueDraggable } from 'vue-draggable-plus'
import { useBoardsStore } from '@/stores/boards'
import { useRealtime } from '@/composables/useRealtime'
import type { Card } from '@/types'

const route = useRoute()
const boards = useBoardsStore()
const boardId = computed(() => String(route.params.id))
const board = computed(() => boards.boards.find((item) => item.id === boardId.value))
const realtime = useRealtime(boardId.value)
const presence = realtime.presence
const search = ref('')
const labelFilter = ref('')
const cardDialog = ref(false)
const activeCard = ref<Card | null>(null)
const newCardTitle = ref('')
const commentText = ref('')

watch(boardId, (id) => boards.fetchBoard(id), { immediate: true })

function openCard(card: Card) {
  activeCard.value = { ...card, checklist: [...card.checklist], comments: [...card.comments], labelIds: [...card.labelIds] }
  cardDialog.value = true
}

function saveCard() {
  if (activeCard.value) boards.updateCard(activeCard.value.id, activeCard.value)
  cardDialog.value = false
}

function addCard(listId: string) {
  if (!newCardTitle.value.trim()) return
  boards.addCard(listId, newCardTitle.value.trim())
  newCardTitle.value = ''
}

function addChecklist() {
  activeCard.value?.checklist.push({ id: crypto.randomUUID(), text: 'New checklist item', done: false })
}

function cardVisible(card: Card) {
  return card.title.toLowerCase().includes(search.value.toLowerCase()) &&
    (!labelFilter.value || card.labelIds.includes(labelFilter.value))
}

function addComment() {
  if (!activeCard.value || !commentText.value.trim()) return
  activeCard.value.comments.push({
    id: crypto.randomUUID(),
    authorId: boards.users[0]?.id ?? 'u1',
    text: commentText.value.trim(),
    createdAt: new Date().toISOString(),
  })
  commentText.value = ''
}

function persistLists() {
  if (board.value) boards.persistBoardLists(board.value.id, board.value.lists)
  realtime.broadcast({ type: 'board-updated', boardId: boardId.value })
}

function assignee(id?: string) {
  return boards.users.find((user) => user.id === id)
}

function label(id: string) {
  return boards.labels.find((item) => item.id === id)
}
</script>

<template>
  <v-container fluid class="board-page" v-if="board">
    <div class="board-heading">
      <div><v-breadcrumbs :items="[{ title: 'Boards', to: '/boards' }, { title: board.title }]" /><h1>{{ board.title }}</h1></div>
      <div class="presence">
        <v-avatar v-for="name in presence" :key="name" size="32" color="primary">{{ name.split(' ').map(x => x[0]).join('') }}</v-avatar>
        <v-chip size="small" class="ml-2">{{ presence.length }} viewing</v-chip>
      </div>
    </div>
    <div class="board-tools">
      <v-text-field v-model="search" density="compact" variant="outlined" hide-details prepend-inner-icon="mdi-magnify" placeholder="Search cards" class="search-field" />
      <v-select v-model="labelFilter" density="compact" variant="outlined" hide-details clearable :items="boards.labels" item-title="name" item-value="id" label="Filter label" class="filter-field" />
    </div>
    <VueDraggable v-model="board.lists" class="kanban-board" item-key="id" handle=".list-title" @change="persistLists">
      <div v-for="list in board.lists" :key="list.id" class="kanban-list">
        <div class="list-title"><h3>{{ list.title }}</h3><span>{{ list.cards.length }}</span></div>
        <VueDraggable v-model="list.cards" :group="{ name: 'cards' }" item-key="id" class="card-stack" @change="persistLists">
          <v-card v-for="card in list.cards.filter(cardVisible)" :key="card.id" class="task-card" elevation="0" border @click="openCard(card)">
            <v-card-text>
              <div class="task-labels"><v-chip v-for="id in card.labelIds" :key="id" size="x-small" :color="label(id)?.color" variant="flat">{{ label(id)?.name }}</v-chip></div>
              <h4>{{ card.title }}</h4>
              <p v-if="card.description" class="task-description">{{ card.description }}</p>
              <div class="task-footer">
                <v-avatar v-if="assignee(card.assigneeId)" size="26" color="surface-variant">{{ assignee(card.assigneeId)?.avatar }}</v-avatar>
                <span v-if="card.dueDate" class="due-date"><v-icon size="15">mdi-calendar-outline</v-icon>{{ card.dueDate.slice(5) }}</span>
                <span v-if="card.comments.length" class="comment-count"><v-icon size="15">mdi-comment-outline</v-icon>{{ card.comments.length }}</span>
              </div>
            </v-card-text>
          </v-card>
        </VueDraggable>
        <div class="add-card">
          <v-text-field v-model="newCardTitle" density="compact" variant="plain" hide-details placeholder="+ Add a card" @keyup.enter="addCard(list.id)" @blur="addCard(list.id)" />
        </div>
      </div>
    </VueDraggable>

    <v-dialog v-model="cardDialog" max-width="720">
      <v-card v-if="activeCard">
        <v-card-title class="d-flex align-center"><span>{{ activeCard.title }}</span><v-spacer /><v-btn icon="mdi-close" variant="text" @click="cardDialog=false" /></v-card-title>
        <v-card-text>
          <v-row>
            <v-col cols="12" md="8">
              <v-text-field v-model="activeCard.title" label="Title" variant="outlined" />
              <v-textarea v-model="activeCard.description" label="Description" variant="outlined" rows="3" />
              <h4 class="mb-2">Checklist</h4>
              <div v-for="item in activeCard.checklist" :key="item.id" class="checklist-row">
                <v-checkbox v-model="item.done" hide-details density="compact" :label="item.text" />
                <v-btn icon="mdi-delete-outline" size="small" variant="text" @click="activeCard!.checklist = activeCard!.checklist.filter(x => x.id !== item.id)" />
              </div>
              <v-btn variant="text" size="small" prepend-icon="mdi-plus" @click="addChecklist">Add checklist item</v-btn>
              <h4 class="mt-5 mb-2">Comments</h4>
              <div v-for="comment in activeCard.comments" :key="comment.id" class="comment"><strong>{{ boards.users.find(u => u.id === comment.authorId)?.name }}</strong><p>{{ comment.text }}</p></div>
              <v-text-field v-model="commentText" label="Write a comment" append-inner-icon="mdi-send" variant="outlined" density="compact" @keyup.enter="addComment" @click:append-inner="addComment" />
            </v-col>
            <v-col cols="12" md="4">
              <v-select v-model="activeCard.assigneeId" label="Assignee" :items="boards.users" item-title="name" item-value="id" variant="outlined" />
              <v-text-field v-model="activeCard.dueDate" label="Due date" type="date" variant="outlined" />
              <v-select v-model="activeCard.labelIds" label="Labels" :items="boards.labels" item-title="name" item-value="id" multiple chips variant="outlined" />
            </v-col>
          </v-row>
        </v-card-text>
        <v-card-actions><v-spacer /><v-btn @click="cardDialog=false">Cancel</v-btn><v-btn color="primary" @click="saveCard">Save</v-btn></v-card-actions>
      </v-card>
    </v-dialog>
  </v-container>
  <v-empty-state v-else icon="mdi-alert-circle-outline" title="Board not found" text="This board may have been deleted." />
</template>
