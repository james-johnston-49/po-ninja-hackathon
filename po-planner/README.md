# PO Planner
1. Create a Supabase project and run `supabase/schema.sql` in its SQL editor.
2. Turn off public sign-ups in the Auth settings, then add your users there.
3. Make someone a PO: `update profiles set role='po' where name='alex';`
4. Copy `.env.example` to `.env.local` and fill it in.
5. `npm install`, then `npm run dev`.
