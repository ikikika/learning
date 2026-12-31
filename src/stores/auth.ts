import { computed, ref } from 'vue'
import { defineStore } from 'pinia'
import type { Role, User } from '@/types'

const users: User[] = [
  { id: 'u1', name: 'Alex Morgan', email: 'alex@taskflow.dev', role: 'admin', avatar: 'AM' },
  { id: 'u2', name: 'Sam Lee', email: 'sam@taskflow.dev', role: 'member', avatar: 'SL' },
  { id: 'u3', name: 'Jamie Kim', email: 'jamie@taskflow.dev', role: 'member', avatar: 'JK' },
]

export const useAuthStore = defineStore('auth', () => {
  const user = ref<User | null>(null)
  const isLoggedIn = computed(() => user.value !== null)
  const role = computed(() => user.value?.role ?? null)

  function restore() {
    const saved = localStorage.getItem('taskflow-session')
    if (saved) user.value = JSON.parse(saved) as User
  }

  async function login(email: string, password: string) {
    await new Promise((resolve) => setTimeout(resolve, 300))
    if (!password) throw new Error('Password is required')
    const found = users.find((item) => item.email.toLowerCase() === email.toLowerCase())
    if (!found) throw new Error('No account found for that email')
    user.value = found
    localStorage.setItem('taskflow-session', JSON.stringify(found))
  }

  async function register(name: string, email: string, password: string) {
    await new Promise((resolve) => setTimeout(resolve, 300))
    if (!name || !email || !password) throw new Error('All fields are required')
    const created: User = { id: crypto.randomUUID(), name, email, role: 'member', avatar: initials(name) }
    user.value = created
    localStorage.setItem('taskflow-session', JSON.stringify(created))
  }

  function logout() {
    user.value = null
    localStorage.removeItem('taskflow-session')
  }

  function setRole(nextRole: Role) {
    if (user.value) user.value = { ...user.value, role: nextRole }
  }

  return { user, isLoggedIn, role, users, restore, login, register, logout, setRole }
})

function initials(name: string) {
  return name
    .split(' ')
    .map((part) => part[0])
    .join('')
    .slice(0, 2)
    .toUpperCase()
}
