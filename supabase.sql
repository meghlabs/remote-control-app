-- MeghLabs Remote Control - Supabase setup
create extension if not exists pgcrypto;

create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  name text,
  created_at timestamptz default now(),
  last_seen timestamptz default now()
);

create table if not exists public.sessions (
  id uuid primary key default gen_random_uuid(),
  device_code text not null,
  status text default 'waiting',
  offer jsonb,
  answer jsonb,
  created_at timestamptz default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  session_id uuid references public.sessions(id) on delete cascade,
  sender text,
  body text,
  created_at timestamptz default now()
);

alter table public.devices enable row level security;
alter table public.sessions enable row level security;
alter table public.messages enable row level security;

drop policy if exists "devices public" on public.devices;
create policy "devices public" on public.devices for all using (true) with check (true);
drop policy if exists "sessions public" on public.sessions;
create policy "sessions public" on public.sessions for all using (true) with check (true);
drop policy if exists "messages public" on public.messages;
create policy "messages public" on public.messages for all using (true) with check (true);
grant select, insert, update, delete on public.devices to anon, authenticated;
grant select, insert, update, delete on public.sessions to anon, authenticated;
grant select, insert, update, delete on public.messages to anon, authenticated;
