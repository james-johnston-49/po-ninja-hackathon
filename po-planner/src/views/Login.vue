<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuth } from '../stores/auth'
const auth = useAuth(), router = useRouter()
const email = ref(''), password = ref(''), error = ref('')
async function submit() {
  error.value = ''
  try { await auth.signIn(email.value, password.value); router.push('/') }
  catch (e) { error.value = e.message }
}
</script>
<template>
  <main class="grid min-h-screen md:grid-cols-2">
    <section class="grid place-content-center bg-gradient-to-br from-violet-100 to-pink-100 p-8 text-center">
      <p class="text-7xl">⭐</p>
      <h1 class="text-3xl font-bold">Good work, in orbit.</h1>
      <p>Plan the sprint. Clear the blockers. Ship the good stuff.</p>
    </section>
    <form class="m-auto w-full max-w-sm space-y-3 p-6" @submit.prevent="submit">
      <h2 class="text-2xl font-bold">Welcome back</h2>
      <input v-model="email" class="input" type="email" placeholder="Email" required />
      <input v-model="password" class="input" type="password" placeholder="Password" required />
      <p v-if="error" class="text-red-600">{{ error }}</p>
      <button class="btn w-full">Sign in</button>
    </form>
  </main>
</template>
