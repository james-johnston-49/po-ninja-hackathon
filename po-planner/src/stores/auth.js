import { defineStore } from 'pinia'
import { supabase } from '../lib/supabase'
export const useAuth = defineStore('auth', {
  state: () => ({ profile: null }),
  actions: {
    async load() {
      const { data: { session } } = await supabase.auth.getSession()
      if (!session) return (this.profile = null)
      const { data } = await supabase.from('profiles').select('*').eq('id', session.user.id).single()
      this.profile = data
    },
    async signIn(email, password) {
      const { error } = await supabase.auth.signInWithPassword({ email, password })
      if (error) throw error
      await this.load()
    },
    async signOut() {
      await supabase.auth.signOut()
      this.profile = null
    },
  },
})
