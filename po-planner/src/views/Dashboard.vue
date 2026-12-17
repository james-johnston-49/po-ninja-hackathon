<script setup>
import { computed, onMounted, ref } from 'vue'
import { supabase } from '../lib/supabase'
import { useAuth } from '../stores/auth'
const auth = useAuth(), tickets = ref([]), error = ref('')
onMounted(async () => {
  const res = await supabase.from('tickets').select('*').neq('status', 'done').order('due_date')
  if (res.error) error.value = res.error.message
  else tickets.value = res.data
})
const isPO = computed(() => auth.profile?.role === 'po')
const focus = computed(() => tickets.value.filter(t => isPO.value ? t.needs_decision : t.status === 'blocked'))
</script>
<template>
  <h1 class="text-3xl font-bold">Good to see you, {{ auth.profile?.name }}.</h1>
  <p v-if="error" class="text-red-600">{{ error }}</p>
  <section class="card mt-6">
    <h2 class="font-bold">{{ isPO ? 'Needs PO decision' : 'Blockers to clear' }}</h2>
    <p v-for="t in focus" :key="t.id" class="border-t border-slate-100 py-2">OP-{{ t.id }} · {{ t.title }} <span class="float-right">{{ t.due_date }}</span></p>
    <p v-if="!focus.length" class="py-2">⭐ No blockers. Suspiciously peaceful.</p>
  </section>
</template>
