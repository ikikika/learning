<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useBoardsStore } from '@/stores/boards'

const boards = useBoardsStore()
const router = useRouter()
const createDialog = ref(false)
const renameDialog = ref(false)
const deleteDialog = ref(false)
const title = ref('')
const selectedId = ref('')
const selectedTitle = ref('')

async function open() {
  await boards.fetchBoards()
}
open()

function create() {
  if (!title.value.trim()) return
  boards.createBoard(title.value.trim())
  title.value = ''
  createDialog.value = false
}

function startRename(board: { id: string; title: string }) {
  selectedId.value = board.id
  selectedTitle.value = board.title
  renameDialog.value = true
}

function rename() {
  boards.renameBoard(selectedId.value, selectedTitle.value)
  renameDialog.value = false
}

function startDelete(board: { id: string; title: string }) {
  selectedId.value = board.id
  selectedTitle.value = board.title
  deleteDialog.value = true
}
</script>

<template>
  <v-container fluid class="page-container">
    <div class="page-heading">
      <div><h1>My boards</h1><p class="muted">Manage projects and collaborate with your team</p></div>
      <v-btn color="primary" prepend-icon="mdi-plus" @click="createDialog = true">New board</v-btn>
    </div>
    <v-progress-linear v-if="boards.loading" indeterminate class="mb-4" />
    <v-row v-if="boards.boards.length" class="mt-2">
      <v-col v-for="board in boards.boards" :key="board.id" cols="12" sm="6" lg="4">
        <v-card class="board-card" elevation="0" border @click="router.push(`/boards/${board.id}`)">
          <div class="board-cover" :class="board.id === 'product' ? 'cover-purple' : 'cover-blue'">
            <v-icon :icon="board.favorite ? 'mdi-star' : 'mdi-view-kanban'" />
          </div>
          <v-card-text>
            <div class="d-flex align-center justify-space-between">
              <h3>{{ board.title }}</h3>
              <v-menu>
                <template #activator="{ props }"><v-btn v-bind="props" icon="mdi-dots-horizontal" variant="text" size="small" @click.stop /></template>
                <v-list density="compact">
                  <v-list-item title="Rename" prepend-icon="mdi-pencil" @click="startRename(board)" />
                  <v-list-item title="Delete" prepend-icon="mdi-delete-outline" @click="startDelete(board)" />
                </v-list>
              </v-menu>
            </div>
            <p class="muted board-description">{{ board.description }}</p>
            <div class="board-meta"><span>{{ board.lists.reduce((n, list) => n + list.cards.length, 0) }} cards</span><span>Updated {{ board.updatedAt }}</span></div>
          </v-card-text>
        </v-card>
      </v-col>
    </v-row>
    <v-empty-state v-else icon="mdi-view-kanban-outline" title="No boards yet" text="Create a board to start tracking work." />

    <v-dialog v-model="createDialog" max-width="460">
      <v-card title="Create board"><v-card-text><v-text-field v-model="title" label="Board name" autofocus /></v-card-text><v-card-actions><v-spacer /><v-btn @click="createDialog=false">Cancel</v-btn><v-btn color="primary" @click="create">Create</v-btn></v-card-actions></v-card>
    </v-dialog>
    <v-dialog v-model="renameDialog" max-width="460">
      <v-card title="Rename board"><v-card-text><v-text-field v-model="selectedTitle" label="Board name" /></v-card-text><v-card-actions><v-spacer /><v-btn @click="renameDialog=false">Cancel</v-btn><v-btn color="primary" @click="rename">Save</v-btn></v-card-actions></v-card>
    </v-dialog>
    <v-dialog v-model="deleteDialog" max-width="460">
      <v-card title="Delete board"><v-card-text>Delete <strong>{{ selectedTitle }}</strong>? This cannot be undone.</v-card-text><v-card-actions><v-spacer /><v-btn @click="deleteDialog=false">Cancel</v-btn><v-btn color="error" @click="boards.deleteBoard(selectedId); deleteDialog=false">Delete</v-btn></v-card-actions></v-card>
    </v-dialog>
  </v-container>
</template>
