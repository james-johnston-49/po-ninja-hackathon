alter table public.tickets
  add column if not exists description text,
  add column if not exists priority text not null default 'medium'
    check (priority in ('low', 'medium', 'high')),
  add column if not exists assignee_id uuid references public.profiles(id) on delete set null;

create table if not exists public.comments (
  id bigint generated always as identity primary key,
  ticket_id bigint not null references public.tickets(id) on delete cascade,
  author_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) > 0),
  created_at timestamptz not null default now()
);

alter table public.comments enable row level security;

grant select, insert, update, delete on public.tickets to authenticated;
grant usage, select on sequence public.tickets_id_seq to authenticated;
grant select, insert on public.comments to authenticated;
grant usage, select on sequence public.comments_id_seq to authenticated;

drop policy if exists "read comments" on public.comments;
create policy "read comments"
  on public.comments
  for select
  to authenticated
  using (true);

drop policy if exists "add own comments" on public.comments;
create policy "add own comments"
  on public.comments
  for insert
  to authenticated
  with check (author_id = auth.uid());
