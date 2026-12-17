<script setup>
import { useRouter } from 'vue-router'
import { useAuth } from '../stores/auth'
const auth = useAuth(), router = useRouter()
async function out() { await auth.signOut(); router.push('/login') }
</script>
<template>
  <div class="flex min-h-screen">
    <aside class="flex w-52 flex-col gap-2 border-r border-slate-200 bg-white p-4">
      <strong class="mb-4 text-xl">🚀 PO Planner</strong>
      <RouterLink to="/" class="rounded-lg p-2" exact-active-class="bg-violet-100 text-violet-700">Dashboard</RouterLink>
      <RouterLink to="/board" class="rounded-lg p-2" active-class="bg-pink-100 text-pink-700">Board</RouterLink>
      <div class="mt-auto text-sm">
        <p class="font-semibold">{{ auth.profile?.name }}</p>
        <p>{{ auth.profile?.role === 'po' ? 'Product Owner' : 'Scrum Master' }}</p>
        <button class="text-violet-700 underline" @click="out">Sign out</button>
      </div>
    </aside>
    <main class="min-w-0 flex-1 p-6"><RouterView /></main>
  </div>
</template>
