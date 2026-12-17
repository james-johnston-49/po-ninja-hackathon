import { createRouter, createWebHistory } from 'vue-router'
import { useAuth } from '../stores/auth'
const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/login', component: () => import('../views/Login.vue') },
    { path: '/', component: () => import('../layouts/AppLayout.vue'), meta: { private: true }, children: [
      { path: '', component: () => import('../views/Dashboard.vue') },
      { path: 'board', component: () => import('../views/Board.vue') },
    ] },
  ],
})
router.beforeEach(async (to) => {
  const auth = useAuth()
  if (!auth.profile) await auth.load()
  if (to.meta.private && !auth.profile) return '/login'
  if (to.path === '/login' && auth.profile) return '/'
})
export default router
