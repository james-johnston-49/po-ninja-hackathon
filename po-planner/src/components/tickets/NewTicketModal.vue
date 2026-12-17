<script setup>
import { reactive, watch } from 'vue'

const props = defineProps({
  open: { type: Boolean, default: false },
  profiles: { type: Array, default: () => [] },
  saving: { type: Boolean, default: false },
  error: { type: String, default: '' }
})
const emit = defineEmits(['close', 'create'])

const form = reactive({
  title: '',
  description: '',
  status: 'todo',
  priority: 'medium',
  assignee_id: '',
  due_date: '',
  needs_decision: false
})

watch(() => props.open, open => {
  if (open) {
    Object.assign(form, {
      title: '',
      description: '',
      status: 'todo',
      priority: 'medium',
      assignee_id: '',
      due_date: '',
      needs_decision: false
    })
  }
})

function submit() {
  if (!form.title.trim()) return
  emit('create', {
    title: form.title.trim(),
    description: form.description.trim() || null,
    status: form.status,
    priority: form.priority,
    assignee_id: form.assignee_id || null,
    due_date: form.due_date || null,
    needs_decision: form.needs_decision
  })
}
</script>

<template>
  <div
    v-if="open"
    class="fixed inset-0 z-50 grid place-items-center bg-[#23143b]/30 p-4 backdrop-blur-[2px]"
    role="presentation"
    @click.self="emit('close')"
    @keydown.esc="emit('close')"
  >
    <form
      class="max-h-[90vh] w-full max-w-md overflow-y-auto rounded-xl border border-violet-100 bg-white p-5 shadow-2xl"
      role="dialog"
      aria-modal="true"
      aria-labelledby="new-ticket-title"
      @submit.prevent="submit"
    >
      <div class="mb-4 flex items-start justify-between border-b border-slate-100 pb-4">
        <div>
          <p class="text-[10px] font-bold uppercase tracking-[.16em] text-violet-600">Ticket board</p>
          <h2 id="new-ticket-title" class="mt-1 text-xl font-bold text-slate-900">New ticket</h2>
          <p class="mt-1 text-xs text-slate-500">Add the details your team needs to get started.</p>
        </div>
        <button type="button" class="grid h-8 w-8 place-items-center rounded-lg text-xl text-slate-400 hover:bg-violet-50 hover:text-slate-700" aria-label="Close" @click="emit('close')">×</button>
      </div>

      <div class="space-y-3.5">
        <p v-if="error" class="rounded-lg border border-red-200 bg-red-50 p-3 text-sm font-semibold text-red-700">{{ error }}</p>
        <label class="block text-sm font-semibold text-slate-700">
          Title <span class="text-red-500">*</span>
          <input v-model="form.title" class="input mt-1 text-sm" required placeholder="What needs to be done?" />
        </label>
        <label class="block text-sm font-semibold text-slate-700">
          Description
          <textarea v-model="form.description" class="input mt-1 min-h-20 resize-y text-sm" placeholder="Add context, acceptance criteria..."></textarea>
        </label>
        <div class="grid grid-cols-2 gap-3">
          <label class="text-sm font-semibold text-slate-700">Status
            <select v-model="form.status" class="input mt-1 text-sm">
              <option value="todo">To do</option>
              <option value="in_progress">In progress</option>
              <option value="blocked">Blocked</option>
              <option value="done">Done</option>
            </select>
          </label>
          <label class="text-sm font-semibold text-slate-700">Priority
            <select v-model="form.priority" class="input mt-1 text-sm">
              <option value="low">Low</option>
              <option value="medium">Medium</option>
              <option value="high">High</option>
            </select>
          </label>
        </div>
        <div class="grid grid-cols-2 gap-3">
          <label class="text-sm font-semibold text-slate-700">Assignee
            <select v-model="form.assignee_id" class="input mt-1 text-sm">
              <option value="">Unassigned</option>
              <option v-for="profile in profiles" :key="profile.id" :value="profile.id">{{ profile.name }}</option>
            </select>
          </label>
          <label class="text-sm font-semibold text-slate-700">Due date
            <input v-model="form.due_date" type="date" class="input mt-1 text-sm" />
          </label>
        </div>
        <label class="flex cursor-pointer items-center justify-between gap-3 rounded-lg border border-pink-100 bg-pink-50/70 px-3 py-2.5">
          <span>
            <span class="block text-sm font-semibold text-pink-800">Needs PO decision</span>
            <span class="mt-0.5 block text-xs text-pink-600">Flag this ticket for product owner review.</span>
          </span>
          <span class="relative inline-flex shrink-0">
            <input v-model="form.needs_decision" type="checkbox" class="peer sr-only" />
            <span class="h-5 w-9 rounded-full bg-slate-300 transition peer-checked:bg-violet-600 peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-violet-600"></span>
            <span class="absolute left-0.5 top-0.5 h-4 w-4 rounded-full bg-white shadow transition peer-checked:translate-x-4"></span>
          </span>
        </label>
      </div>
      <div class="mt-5 flex justify-end gap-2 border-t border-slate-100 pt-4">
        <button type="button" class="rounded-lg border border-slate-200 px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50" @click="emit('close')">Cancel</button>
        <button type="submit" class="btn" :disabled="saving">{{ saving ? 'Creating...' : 'Create ticket' }}</button>
      </div>
    </form>
  </div>
</template>
