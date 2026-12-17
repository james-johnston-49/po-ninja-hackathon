create table profiles (
  id uuid primary key references auth.users on delete cascade,
  name text not null,
  role text not null default 'sm' check (role in ('po','sm'))
);
create table tickets (
  id bigint generated always as identity primary key,
  title text not null,
  status text not null default 'todo' check (status in ('todo','in_progress','blocked','done')),
  needs_decision boolean not null default false,
  due_date date
);
alter table profiles enable row level security;
alter table tickets enable row level security;
create policy "read profiles" on profiles for select to authenticated using (true);
-- One shared team workspace: every signed-in user can work on tickets.
create policy "team tickets" on tickets for all to authenticated using (true) with check (true);

create function handle_new_user() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, name) values (new.id, split_part(new.email, '@', 1));
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function handle_new_user();
