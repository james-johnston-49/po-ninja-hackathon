<script setup>
import { onMounted, ref } from 'vue'
import confetti from 'canvas-confetti'
import { supabase } from '../lib/supabase'
const columns = { todo: ['To do', 'bg-slate-100'], in_progress: ['In progress', 'bg-blue-50'], blocked: ['Blocked', 'bg-red-50'], done: ['Done', 'bg-green-50'] }
const tickets = ref([]), title = ref(''), due = ref(''), error = ref('')
async function load() {
  const res = await supabase.from('tickets').select('*').order('id')
  if (res.error) error.value = res.error.message
  else tickets.value = res.data
}
async function add() {
  const res = await supabase.from('tickets').insert({ title: title.value, due_date: due.value || null })
  if (res.error) return (error.value = res.error.message)
  title.value = due.value = ''
  load()
}
async function update(t, changes) {
  const res = await supabase.from('tickets').update(changes).eq('id', t.id)
  if (res.error) error.value = res.error.message
  else if (changes.status === 'done') confetti()
  load()
}
onMounted(load)
</script>
<template>
  <h1 class="text-3xl font-bold">Ticket board</h1>
  <form class="my-4 flex gap-2" @submit.prevent="add">
    <input v-model="title" class="input" placeholder="New ticket title" required />
    <input v-model="due" class="input !w-44" type="date" />
    <button class="btn whitespace-nowrap">New ticket</button>
  </form>
  <p v-if="error" class="text-red-600">{{ error }}</p>
  <div class="grid gap-3 md:grid-cols-4">
    <section v-for="([label, colour], key) in columns" :key="key" class="space-y-2 rounded-2xl p-3" :class="colour">
      <h2 class="font-bold">{{ label }}</h2>
      <article v-for="t in tickets.filter(x => x.status === key)" :key="t.id" class="card space-y-2">
        <p class="text-xs">OP-{{ t.id }} <span class="float-right">{{ t.due_date }}</span></p>
        <p class="font-semibold">{{ t.title }}</p>
        <label class="block text-sm text-pink-700"><input type="checkbox" :checked="t.needs_decision" @change="update(t, { needs_decision: $event.target.checked })" /> Needs PO decision</label>
        <select class="input" :value="t.status" @change="update(t, { status: $event.target.value })">
          <option v-for="(c, k) in columns" :key="k" :value="k">{{ c[0] }}</option>
        </select>
      </article>
    </section>
  </div>
</template>
