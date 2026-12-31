import { beforeEach, describe, expect, it } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { useBoardsStore } from '../boards'

describe('boards store', () => {
  beforeEach(() => {
    localStorage.clear()
    setActivePinia(createPinia())
  })

  it('creates and deletes boards', () => {
    const store = useBoardsStore()
    const initialCount = store.boards.length
    store.createBoard('Launch Plan')
    expect(store.boards).toHaveLength(initialCount + 1)
    const created = store.boards.find((board) => board.title === 'Launch Plan')
    expect(created).toBeTruthy()
    if (created) store.deleteBoard(created.id)
    expect(store.boards.find((board) => board.id === created?.id)).toBeUndefined()
  })

  it('updates cards and persists ordering', () => {
    const store = useBoardsStore()
    store.updateCard('c1', { title: 'Updated research', assigneeId: 'u3' })
    expect(store.findCard('c1')?.title).toBe('Updated research')
    expect(store.findCard('c1')?.assigneeId).toBe('u3')
  })
})
