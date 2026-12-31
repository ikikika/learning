export type Role = 'admin' | 'member' | 'viewer'

export interface User {
  id: string
  name: string
  email: string
  role: Role
  avatar: string
}

export interface Label {
  id: string
  name: string
  color: string
}

export interface Comment {
  id: string
  authorId: string
  text: string
  createdAt: string
}

export interface ChecklistItem {
  id: string
  text: string
  done: boolean
}

export interface Card {
  id: string
  title: string
  description: string
  assigneeId?: string
  dueDate?: string
  labelIds: string[]
  comments: Comment[]
  checklist: ChecklistItem[]
}

export interface BoardList {
  id: string
  title: string
  cards: Card[]
}

export interface Board {
  id: string
  title: string
  description: string
  favorite: boolean
  lists: BoardList[]
  updatedAt: string
}
