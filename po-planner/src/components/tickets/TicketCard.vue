<script setup>
const props = defineProps({
  ticket: { type: Object, required: true }
})

const emit = defineEmits(['open'])

const priorityStyles = {
  high: 'border-red-200 bg-red-50 text-red-700',
  medium: 'border-amber-200 bg-amber-50 text-amber-700',
  low: 'border-violet-200 bg-violet-50 text-violet-700'
}
const avatarStyles = [
  'bg-violet-100 text-violet-700',
  'bg-rose-100 text-rose-700',
  'bg-sky-100 text-sky-700',
  'bg-emerald-100 text-emerald-700',
  'bg-amber-100 text-amber-700'
]

function initials(profile) {
  if (!profile?.name) return '?'
  return profile.name.split(/\s+/).map(part => part[0]).join('').slice(0, 2).toUpperCase()
}

function avatarStyle(profile) {
  if (!profile?.name) return 'bg-slate-100 text-slate-500'
  const tone = [...profile.name].reduce((sum, character) => sum + character.charCodeAt(0), 0) % avatarStyles.length
  return avatarStyles[tone]
}

function formatDate(date) {
  if (!date) return 'No due date'
  return new Intl.DateTimeFormat('en', { month: 'short', day: 'numeric' }).format(new Date(`${date}T00:00:00`))
}
</script>

<template>
  <article
    class="group cursor-pointer rounded-lg border border-slate-200/90 bg-white p-3 shadow-sm transition hover:-translate-y-0.5 hover:border-violet-300 hover:shadow-md"
    role="button"
    tabindex="0"
    @click="emit('open', ticket)"
    @keydown.enter="emit('open', ticket)"
    @keydown.space.prevent="emit('open', ticket)"
  >
    <div class="mb-2 flex items-center justify-between">
      <span class="text-[11px] font-bold text-slate-400">OP-{{ ticket.id }}</span>
      <span
        class="rounded px-1.5 py-0.5 text-[9px] font-bold uppercase tracking-wide"
        :class="priorityStyles[ticket.priority] || priorityStyles.medium"
      >
        {{ ticket.priority || 'medium' }}
      </span>
    </div>
    <h3 class="mb-2.5 leading-snug font-semibold text-slate-900 group-hover:text-violet-700">{{ ticket.title }}</h3>
    <p v-if="ticket.description" class="mb-3 line-clamp-2 text-xs leading-relaxed text-slate-500">{{ ticket.description }}</p>
    <div v-if="ticket.needs_decision" class="mb-3 inline-flex items-center gap-1.5 rounded-md bg-pink-50 px-2 py-1 text-[10px] font-semibold text-pink-700">
      <span class="h-1.5 w-1.5 rounded-full bg-pink-500"></span>
      Needs PO decision
    </div>
    <div class="flex items-center justify-between border-t border-slate-100 pt-2.5">
      <div
        class="grid h-6 w-6 place-items-center rounded-full text-[9px] font-bold ring-2 ring-white"
        :class="avatarStyle(ticket.assignee)"
        :title="ticket.assignee?.name || 'Unassigned'"
      >
        {{ initials(ticket.assignee) }}
      </div>
      <span class="flex items-center gap-1 text-[11px] text-slate-500">
        <svg v-if="ticket.due_date" class="h-3 w-3" viewBox="0 0 16 16" fill="none" aria-hidden="true">
          <rect x="2.25" y="3.25" width="11.5" height="10.5" rx="1.5" stroke="currentColor" stroke-width="1.3"/>
          <path d="M5 2v2.5M11 2v2.5M2.5 6h11" stroke="currentColor" stroke-width="1.3" stroke-linecap="round"/>
        </svg>
        {{ formatDate(ticket.due_date) }}
      </span>
    </div>
  </article>
</template>
