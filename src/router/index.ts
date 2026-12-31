import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/login', name: 'login', component: () => import('@/views/LoginView.vue'), meta: { auth: false, title: 'Sign in' } },
    { path: '/register', name: 'register', component: () => import('@/views/RegisterView.vue'), meta: { auth: false, title: 'Create account' } },
    { path: '/', redirect: '/dashboard' },
    { path: '/dashboard', name: 'dashboard', component: () => import('@/views/DashboardView.vue'), meta: { auth: true, title: 'Dashboard' } },
    { path: '/boards', name: 'boards', component: () => import('@/views/BoardsView.vue'), meta: { auth: true, title: 'Boards' } },
    { path: '/boards/:id', name: 'board', component: () => import('@/views/BoardView.vue'), meta: { auth: true, title: 'Board' } },
    { path: '/settings', name: 'settings', component: () => import('@/views/SettingsView.vue'), meta: { auth: true, title: 'Settings' } },
  ],
})

router.beforeEach((to) => {
  const auth = useAuthStore()
  if (!auth.user) auth.restore()
  if (to.meta.auth && !auth.isLoggedIn) return { name: 'login', query: { redirect: to.fullPath } }
  if (!to.meta.auth && auth.isLoggedIn && (to.name === 'login' || to.name === 'register')) return { name: 'dashboard' }
})

router.afterEach((to) => {
  document.title = `${String(to.meta.title ?? 'TaskFlow')} · TaskFlow`
})

export default router
