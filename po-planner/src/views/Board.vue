<script setup>
import { computed, onMounted, ref } from 'vue'
import confetti from 'canvas-confetti'
import { supabase } from '../lib/supabase'
import TicketCard from '../components/tickets/TicketCard.vue'
import NewTicketModal from '../components/tickets/NewTicketModal.vue'
import TicketPanel from '../components/tickets/TicketPanel.vue'

const columns = {
  todo: ['To do', 'bg-[#f4f0f8]', 'bg-violet-400'],
  in_progress: ['In progress', 'bg-[#edf4ff]', 'bg-blue-400'],
  blocked: ['Blocked', 'bg-[#fff0f2]', 'bg-rose-400'],
  done: ['Done', 'bg-[#eef8f1]', 'bg-emerald-400']
}

const tickets = ref([])
const profiles = ref([])
const search = ref('')
const assigneeFilter = ref('')
const error = ref('')
const loading = ref(false)
const creating = ref(false)
const showNewTicket = ref(false)
const selectedTicket = ref(null)

const filteredTickets = computed(() => {
  const query = search.value.trim().toLowerCase()
  return tickets.value.filter(ticket => {
    const matchesSearch = !query
      || ticket.title.toLowerCase().includes(query)
      || `op-${ticket.id}`.includes(query)
    const matchesAssignee = !assigneeFilter.value
      || (assigneeFilter.value === 'unassigned' && !ticket.assignee_id)
      || ticket.assignee_id === assigneeFilter.value
    return matchesSearch && matchesAssignee
  })
})

async function load() {
  loading.value = true
  error.value = ''
  const [ticketResult, profileResult] = await Promise.all([
    supabase
      .from('tickets')
      .select('*, assignee:profiles(id,name)')
      .order('id'),
    supabase
      .from('profiles')
      .select('id,name')
      .order('name')
  ])
  loading.value = false
  if (ticketResult.error) error.value = ticketResult.error.message
  else tickets.value = ticketResult.data || []
  if (profileResult.error) error.value = profileResult.error.message
  else profiles.value = profileResult.data || []
}

async function createTicket(payload) {
  creating.value = true
  error.value = ''
  const { data, error: requestError } = await supabase
    .from('tickets')
    .insert(payload)
    .select('*, assignee:profiles(id,name)')
    .single()
  creating.value = false
  if (requestError) {
    error.value = requestError.message
    return
  }
  tickets.value.push(data)
  showNewTicket.value = false
  if (data.status === 'done') celebrate()
}

function openTicket(ticket) {
  selectedTicket.value = ticket
}

function startNewTicket() {
  error.value = ''
  showNewTicket.value = true
}

function replaceTicket(updated) {
  const index = tickets.value.findIndex(ticket => ticket.id === updated.id)
  if (index !== -1) tickets.value.splice(index, 1, updated)
  selectedTicket.value = updated
}

function celebrate() {
  confetti({
    particleCount: 120,
    spread: 70,
    origin: { y: 0.7 }
  })
}

function ticketUpdated(updated) {
  const previous = tickets.value.find(ticket => ticket.id === updated.id)
  replaceTicket(updated)
  if (previous?.status !== 'done' && updated.status === 'done') celebrate()
}

onMounted(load)
</script>

<template>
  <div class="mb-5 flex flex-wrap items-end justify-between gap-4">
    <div>
      <p class="text-xs font-semibold tracking-wide text-slate-500">Product owner workspace <span class="px-1 text-violet-300">/</span> Sprint tickets</p>
      <h1 class="mt-1 text-3xl font-bold tracking-tight text-slate-900">Ticket board</h1>
      <p class="mt-1 text-sm text-slate-500">Keep the sprint moving, one ticket at a time.</p>
    </div>
    <button type="button" class="btn whitespace-nowrap shadow-sm transition hover:-translate-y-0.5 hover:shadow-md" @click="startNewTicket">
      <span class="mr-1 text-lg leading-none">+</span> New ticket
    </button>
  </div>

  <div class="mb-5 flex flex-wrap items-center gap-2 rounded-xl border border-slate-200 bg-white p-2 shadow-sm">
    <label class="relative min-w-56 flex-1">
      <span class="sr-only">Search tickets</span>
      <input v-model="search" class="input border-0 bg-transparent pl-10 shadow-none focus:ring-0" placeholder="Search tickets..." />
      <span class="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400">⌕</span>
    </label>
    <label class="w-full sm:w-52">
      <span class="sr-only">Filter by assignee</span>
      <select v-model="assigneeFilter" class="input border-0 bg-slate-50 shadow-none focus:ring-0">
        <option value="">All assignees</option>
        <option value="unassigned">Unassigned</option>
        <option v-for="profile in profiles" :key="profile.id" :value="profile.id">{{ profile.name }}</option>
      </select>
    </label>
  </div>

  <p v-if="error" class="mb-4 rounded-lg border border-red-200 bg-red-50 p-3 text-sm font-semibold text-red-700">{{ error }}</p>
  <p v-if="loading" class="mb-4 text-sm text-slate-500">Loading tickets...</p>

  <div class="grid items-start gap-3 xl:grid-cols-4 md:grid-cols-2">
    <section v-for="([label, colour, marker], key) in columns" :key="key" class="min-h-72 space-y-2.5 rounded-xl border border-slate-200/70 p-2.5" :class="colour">
      <div class="flex items-center justify-between px-1 pb-1">
        <h2 class="flex items-center gap-2 text-xs font-bold uppercase tracking-wide text-slate-700">
          <span class="h-2 w-2 rounded-full" :class="marker"></span>
          {{ label }}
        </h2>
        <span class="rounded-md bg-white/80 px-2 py-0.5 text-xs font-bold text-slate-500">
          {{ filteredTickets.filter(ticket => ticket.status === key).length }}
        </span>
      </div>
      <TicketCard
        v-for="ticket in filteredTickets.filter(ticket => ticket.status === key)"
        :key="ticket.id"
        :ticket="ticket"
        @open="openTicket"
      />
      <div
        v-if="filteredTickets.filter(ticket => ticket.status === key).length === 0"
        class="rounded-lg border border-dashed border-slate-300/80 bg-white/45 px-3 py-7 text-center text-xs leading-relaxed text-slate-500"
      >
        <span class="mb-1 block text-lg">{{ search || assigneeFilter ? '⌕' : '✦' }}</span>
        {{ search || assigneeFilter ? 'No matching tickets. Try another search.' : 'All clear here for now.' }}
      </div>
    </section>
  </div>

  <NewTicketModal
    :open="showNewTicket"
    :profiles="profiles"
    :saving="creating"
    :error="error"
    @close="showNewTicket = false"
    @create="createTicket"
  />
  <TicketPanel
    :ticket="selectedTicket"
    :profiles="profiles"
    @close="selectedTicket = null"
    @update="ticketUpdated"
    @done="ticketUpdated"
  />
</template>
