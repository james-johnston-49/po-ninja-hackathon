<script setup>
import { computed, reactive, ref, watch } from 'vue'
import { supabase } from '../../lib/supabase'

const props = defineProps({
  ticket: { type: Object, default: null },
  profiles: { type: Array, default: () => [] },
  currentUserId: { type: String, default: null }
})
const emit = defineEmits(['close', 'update', 'done'])

const form = reactive({
  title: '', description: '', status: 'todo', priority: 'medium',
  assignee_id: '', due_date: '', needs_decision: false
})
const comments = ref([])
const commentBody = ref('')
const loadingComments = ref(false)
const saving = ref(false)
const commenting = ref(false)
const error = ref('')
const commentsRequest = ref(0)

watch(() => props.ticket, ticket => {
  if (!ticket) {
    commentsRequest.value++
    comments.value = []
    return
  }
  Object.assign(form, {
    title: ticket.title || '',
    description: ticket.description || '',
    status: ticket.status || 'todo',
    priority: ticket.priority || 'medium',
    assignee_id: ticket.assignee_id || '',
    due_date: ticket.due_date || '',
    needs_decision: !!ticket.needs_decision
  })
  loadComments(ticket.id)
}, { immediate: true })

async function loadComments(ticketId) {
  const requestId = ++commentsRequest.value
  loadingComments.value = true
  error.value = ''
  comments.value = []
  const { data, error: requestError } = await supabase
    .from('comments')
    .select('*, author:profiles!comments_author_id_fkey(id,name)')
    .eq('ticket_id', ticketId)
    .order('created_at', { ascending: true })
  if (requestId !== commentsRequest.value) return
  loadingComments.value = false
  if (requestError) error.value = requestError.message
  else comments.value = data || []
}

async function save(changes = {}) {
  if (!props.ticket) return
  saving.value = true
  error.value = ''
  const payload = {
    title: form.title.trim(),
    description: form.description.trim() || null,
    status: form.status,
    priority: form.priority,
    assignee_id: form.assignee_id || null,
    due_date: form.due_date || null,
    needs_decision: form.needs_decision,
    ...changes
  }
  if (!payload.title) {
    error.value = 'Title is required.'
    saving.value = false
    return
  }
  const { data, error: requestError } = await supabase
    .from('tickets')
    .update(payload)
    .eq('id', props.ticket.id)
    .select('*, assignee:profiles(id,name)')
    .single()
  saving.value = false
  if (requestError) {
    error.value = requestError.message
    return
  }
  emit('update', data)
  return data
}

async function resolve() {
  form.status = 'done'
  form.needs_decision = false
  const updated = await save({ status: 'done', needs_decision: false })
  if (updated) emit('done', updated)
}

async function addComment() {
  if (!commentBody.value.trim() || !props.ticket) return
  commenting.value = true
  error.value = ''
  const { data, error: requestError } = await supabase
    .from('comments')
    .insert({
      ticket_id: props.ticket.id,
      body: commentBody.value.trim()
    })
    .select('*, author:profiles!comments_author_id_fkey(id,name)')
    .single()
  commenting.value = false
  if (requestError) error.value = requestError.message
  else {
    comments.value.push(data)
    commentBody.value = ''
  }
}

function formatCommentDate(date) {
  return new Intl.DateTimeFormat('en', { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(date))
}

function initials(name) {
  if (!name) return '?'
  return name.split(/\s+/).map(part => part[0]).join('').slice(0, 2).toUpperCase()
}

const canSave = computed(() => !!form.title.trim())
</script>

<template>
  <div v-if="ticket" class="fixed inset-0 z-50" role="presentation" @keydown.esc="emit('close')">
    <button class="absolute inset-0 h-full w-full bg-slate-950/35" aria-label="Close ticket panel" @click="emit('close')"></button>
    <aside
      class="absolute right-0 top-0 flex h-full w-full max-w-lg flex-col overflow-y-auto border-l border-violet-100 bg-white shadow-2xl"
      role="dialog"
      aria-modal="true"
      aria-label="Ticket details"
    >
      <header class="sticky top-0 z-10 flex shrink-0 items-center justify-between border-b border-slate-100 bg-white px-5 py-3.5">
        <div>
          <p class="text-[10px] font-bold uppercase tracking-wider text-violet-500">Ticket details</p>
          <p class="mt-0.5 text-xs font-semibold text-slate-400">OP-{{ ticket.id }}</p>
        </div>
        <button type="button" class="grid h-8 w-8 place-items-center rounded-lg text-xl text-slate-400 hover:bg-violet-50 hover:text-slate-700" aria-label="Close" @click="emit('close')">×</button>
      </header>

      <div class="min-h-0 flex-1 overflow-y-auto">
        <div class="space-y-4 p-5">
          <p v-if="error" class="rounded-lg border border-red-200 bg-red-50 p-3 text-sm font-semibold text-red-700">{{ error }}</p>

          <label class="block text-[10px] font-bold uppercase tracking-wide text-slate-400">
            Title
            <input v-model="form.title" class="input mt-1 border-0 bg-slate-50 px-3 py-2 text-base font-bold text-slate-900 shadow-none focus:ring-1 focus:ring-violet-300" required />
          </label>
          <label class="block text-[10px] font-bold uppercase tracking-wide text-slate-400">
            Description
            <textarea v-model="form.description" class="input mt-1 min-h-20 resize-y border-slate-200 text-sm font-normal normal-case tracking-normal text-slate-700" placeholder="Add a description..."></textarea>
          </label>
          <div class="grid grid-cols-2 gap-3">
            <label class="text-[10px] font-bold uppercase tracking-wide text-slate-400">Status
              <select v-model="form.status" class="input mt-1 border-slate-200 bg-white text-xs font-semibold normal-case tracking-normal text-slate-700">
                <option value="todo">To do</option>
                <option value="in_progress">In progress</option>
                <option value="blocked">Blocked</option>
                <option value="done">Done</option>
              </select>
            </label>
            <label class="text-[10px] font-bold uppercase tracking-wide text-slate-400">Priority
              <select v-model="form.priority" class="input mt-1 border-slate-200 bg-white text-xs font-semibold normal-case tracking-normal text-slate-700">
                <option value="low">Low</option>
                <option value="medium">Medium</option>
                <option value="high">High</option>
              </select>
            </label>
          </div>
          <div class="grid grid-cols-2 gap-3">
            <label class="text-[10px] font-bold uppercase tracking-wide text-slate-400">Assignee
              <select v-model="form.assignee_id" class="input mt-1 border-slate-200 bg-white text-xs font-semibold normal-case tracking-normal text-slate-700">
                <option value="">Unassigned</option>
                <option v-for="profile in profiles" :key="profile.id" :value="profile.id">{{ profile.name }}</option>
              </select>
            </label>
            <label class="text-[10px] font-bold uppercase tracking-wide text-slate-400">Due date
              <input v-model="form.due_date" type="date" class="input mt-1 border-slate-200 bg-white text-xs font-semibold normal-case tracking-normal text-slate-700" />
            </label>
          </div>
          <label class="flex cursor-pointer items-center justify-between gap-3 rounded-lg border border-pink-100 bg-pink-50/70 px-3 py-2.5">
            <span>
              <span class="block text-xs font-bold text-pink-800">Needs PO decision</span>
              <span class="mt-0.5 block text-[11px] text-pink-600">Flag this ticket for product owner review.</span>
            </span>
            <span class="relative inline-flex shrink-0">
              <input v-model="form.needs_decision" type="checkbox" class="peer sr-only" />
              <span class="h-5 w-9 rounded-full bg-slate-300 transition peer-checked:bg-violet-600 peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-violet-600"></span>
              <span class="absolute left-0.5 top-0.5 h-4 w-4 rounded-full bg-white shadow transition peer-checked:translate-x-4"></span>
            </span>
          </label>

          <section class="border-t border-slate-100 pt-4">
            <div class="mb-3 flex items-center justify-between">
              <h3 class="text-sm font-bold text-slate-900">Comments</h3>
              <span class="rounded-full bg-violet-50 px-2 py-0.5 text-[10px] font-bold text-violet-600">{{ comments.length }}</span>
            </div>
            <p v-if="loadingComments" class="py-3 text-center text-xs text-slate-500">Loading comments...</p>
            <p v-else-if="!comments.length" class="rounded-lg border border-dashed border-violet-200 bg-violet-50/40 p-4 text-center text-xs text-slate-500">No comments yet. Start the conversation.</p>
            <div v-for="comment in comments" :key="comment.id" class="mb-3 flex gap-2.5">
              <div class="grid h-7 w-7 shrink-0 place-items-center rounded-full bg-violet-100 text-[10px] font-bold text-violet-700">
                {{ initials(comment.author?.name) }}
              </div>
              <div class="min-w-0 flex-1">
                <div class="mb-1 flex items-center justify-between gap-2">
                  <span class="text-xs font-bold text-slate-800">{{ comment.author?.name || 'Team member' }}</span>
                  <time class="text-[9px] text-slate-400">{{ formatCommentDate(comment.created_at) }}</time>
                </div>
                <p class="rounded-r-lg rounded-bl-lg bg-slate-50 px-3 py-2 text-xs leading-relaxed whitespace-pre-wrap text-slate-700">{{ comment.body }}</p>
              </div>
            </div>
            <form class="mt-3 rounded-lg border border-slate-200 bg-white p-2" @submit.prevent="addComment">
              <textarea v-model="commentBody" class="w-full resize-none border-0 bg-transparent p-1 text-xs text-slate-700 outline-none placeholder:text-slate-400 focus:ring-0" rows="2" placeholder="Write a comment..." required></textarea>
              <div class="flex justify-end border-t border-slate-100 pt-2">
                <button type="submit" class="rounded-md bg-violet-600 px-3 py-1.5 text-[11px] font-bold text-white transition hover:bg-violet-700 disabled:opacity-50" :disabled="commenting || !commentBody.trim()">{{ commenting ? 'Adding...' : 'Add comment' }}</button>
              </div>
            </form>
          </section>
        </div>
      </div>

      <footer class="sticky bottom-0 shrink-0 border-t border-slate-100 bg-white p-4">
        <div class="grid grid-cols-[auto_1fr] gap-2">
          <button type="button" class="rounded-lg border border-violet-200 px-3 py-2 text-xs font-semibold text-violet-700 hover:bg-violet-50 disabled:opacity-50" :disabled="saving || !canSave" @click="save()">
            {{ saving ? 'Saving...' : 'Save changes' }}
          </button>
          <button type="button" class="rounded-lg bg-violet-600 px-3 py-2 text-xs font-bold text-white shadow-sm transition hover:bg-violet-700 disabled:opacity-50" :disabled="saving" @click="resolve">
            {{ saving ? 'Saving...' : 'Resolve & mark Done' }}
          </button>
        </div>
      </footer>
    </aside>
  </div>
</template>
