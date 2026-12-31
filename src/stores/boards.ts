import { computed, ref } from 'vue'
import { defineStore } from 'pinia'
import type { Board, BoardList, Card, Label, User } from '@/types'

export const users: User[] = [
  { id: 'u1', name: 'Alex Morgan', email: 'alex@taskflow.dev', role: 'admin', avatar: 'AM' },
  { id: 'u2', name: 'Sam Lee', email: 'sam@taskflow.dev', role: 'member', avatar: 'SL' },
  { id: 'u3', name: 'Jamie Kim', email: 'jamie@taskflow.dev', role: 'member', avatar: 'JK' },
]

export const labels: Label[] = [
  { id: 'l1', name: 'Design', color: '#9b87f5' },
  { id: 'l2', name: 'Development', color: '#3b82f6' },
  { id: 'l3', name: 'Marketing', color: '#f59e0b' },
  { id: 'l4', name: 'Priority', color: '#ef4444' },
]

const seed: Board[] = [
  {
    id: 'product',
    title: 'Product Launch',
    description: 'Plan and launch the next major product release',
    favorite: true,
    updatedAt: '2026-12-28',
    lists: [
      {
        id: 'backlog',
        title: 'Backlog',
        cards: [
          { id: 'c1', title: 'Research competitor pricing', description: 'Compile a pricing comparison across key competitors.', assigneeId: 'u2', dueDate: '2027-01-05', labelIds: ['l3'], comments: [{ id: 'cm1', authorId: 'u1', text: 'Focus on the enterprise tiers.', createdAt: '2026-12-20' }], checklist: [{ id: 'ch1', text: 'Identify competitors', done: true }, { id: 'ch2', text: 'Build comparison', done: false }] },
          { id: 'c2', title: 'Update onboarding emails', description: 'Refresh the first-run email sequence.', assigneeId: 'u3', dueDate: '2027-01-08', labelIds: ['l3', 'l1'], comments: [], checklist: [] },
        ],
      },
      {
        id: 'todo',
        title: 'To Do',
        cards: [
          { id: 'c3', title: 'Design launch landing page', description: 'Create responsive high-fidelity screens.', assigneeId: 'u2', dueDate: '2027-01-02', labelIds: ['l1', 'l4'], comments: [], checklist: [{ id: 'ch3', text: 'Desktop concept', done: true }, { id: 'ch4', text: 'Mobile concept', done: false }] },
          { id: 'c4', title: 'Prepare analytics events', description: 'Document and implement launch funnel events.', assigneeId: 'u1', dueDate: '2027-01-10', labelIds: ['l2'], comments: [], checklist: [] },
        ],
      },
      {
        id: 'progress',
        title: 'In Progress',
        cards: [
          { id: 'c5', title: 'Build billing settings', description: 'Add plan and billing management screens.', assigneeId: 'u1', dueDate: '2026-12-30', labelIds: ['l2', 'l4'], comments: [{ id: 'cm2', authorId: 'u2', text: 'The API contract is ready.', createdAt: '2026-12-27' }], checklist: [{ id: 'ch5', text: 'UI', done: true }, { id: 'ch6', text: 'API integration', done: false }] },
        ],
      },
      {
        id: 'done',
        title: 'Done',
        cards: [
          { id: 'c6', title: 'Approve brand assets', description: 'Finalize the launch visual toolkit.', assigneeId: 'u3', dueDate: '2026-12-18', labelIds: ['l1'], comments: [], checklist: [{ id: 'ch7', text: 'Brand review', done: true }] },
        ],
      },
    ],
  },
  {
    id: 'website',
    title: 'Website Redesign',
    description: 'Refresh the marketing site and documentation',
    favorite: false,
    updatedAt: '2026-12-24',
    lists: [
      { id: 'w1', title: 'Ideas', cards: [{ id: 'w-c1', title: 'Explore new navigation', description: 'Prototype a simpler information architecture.', assigneeId: 'u2', labelIds: ['l1'], comments: [], checklist: [] }] },
      { id: 'w2', title: 'Doing', cards: [{ id: 'w-c2', title: 'Homepage wireframes', description: 'Create and validate homepage concepts.', assigneeId: 'u3', dueDate: '2027-01-15', labelIds: ['l1'], comments: [], checklist: [] }] },
      { id: 'w3', title: 'Complete', cards: [] },
    ],
  },
]

export const useBoardsStore = defineStore('boards', () => {
  const boards = ref<Board[]>(load())
  const loading = ref(false)
  const activeBoardId = ref<string | null>('product')

  const activeBoard = computed(() => boards.value.find((board) => board.id === activeBoardId.value) ?? null)
  const allCards = computed(() => boards.value.flatMap((board) => board.lists.flatMap((list) => list.cards)))
  const overdueCards = computed(() => allCards.value.filter((card) => card.dueDate && card.dueDate < '2026-12-29'))

  function load() {
    const saved = localStorage.getItem('taskflow-boards')
    return saved ? (JSON.parse(saved) as Board[]) : seed
  }

  function persist() {
    localStorage.setItem('taskflow-boards', JSON.stringify(boards.value))
  }

  async function fetchBoards() {
    loading.value = true
    await new Promise((resolve) => setTimeout(resolve, 250))
    loading.value = false
  }

  async function fetchBoard(id: string) {
    loading.value = true
    await new Promise((resolve) => setTimeout(resolve, 250))
    activeBoardId.value = id
    loading.value = false
  }

  function createBoard(title: string) {
    const board: Board = { id: crypto.randomUUID(), title, description: 'A new collaborative board', favorite: false, updatedAt: new Date().toISOString().slice(0, 10), lists: [{ id: crypto.randomUUID(), title: 'To Do', cards: [] }, { id: crypto.randomUUID(), title: 'In Progress', cards: [] }, { id: crypto.randomUUID(), title: 'Done', cards: [] }] }
    boards.value.unshift(board)
    persist()
  }

  function renameBoard(id: string, title: string) {
    const board = boards.value.find((item) => item.id === id)
    if (board) board.title = title
    persist()
  }

  function deleteBoard(id: string) {
    boards.value = boards.value.filter((board) => board.id !== id)
    persist()
  }

  function addList(boardId: string, title: string) {
    const board = boards.value.find((item) => item.id === boardId)
    if (board) board.lists.push({ id: crypto.randomUUID(), title, cards: [] })
    persist()
  }

  function updateCard(cardId: string, patch: Partial<Card>) {
    for (const board of boards.value) {
      for (const list of board.lists) {
        const card = list.cards.find((item) => item.id === cardId)
        if (card) Object.assign(card, patch)
      }
    }
    persist()
  }

  function addCard(listId: string, title: string) {
    for (const board of boards.value) {
      const list = board.lists.find((item) => item.id === listId)
      if (list) list.cards.push({ id: crypto.randomUUID(), title, description: '', labelIds: [], comments: [], checklist: [] })
    }
    persist()
  }

  function findCard(cardId: string) {
    for (const board of boards.value) {
      for (const list of board.lists) {
        const card = list.cards.find((item) => item.id === cardId)
        if (card) return card
      }
    }
    return null
  }

  function persistBoardLists(boardId: string, lists: BoardList[]) {
    const board = boards.value.find((item) => item.id === boardId)
    if (board) board.lists = lists
    persist()
  }

  return { boards, loading, activeBoardId, activeBoard, allCards, overdueCards, users, labels, fetchBoards, fetchBoard, createBoard, renameBoard, deleteBoard, addList, updateCard, addCard, findCard, persistBoardLists }
})
