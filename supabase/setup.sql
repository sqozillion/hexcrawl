-- Hexcrawl Tracker: database setup
-- Run this once in Supabase: SQL Editor > New query > paste > Run.
-- Safe to run again; it only creates what is missing and resets the rules.

-- 1. Tables ---------------------------------------------------------------
-- Full hex data, including GM notes. Only GMs can read or write it.
create table if not exists public.hexes_gm (
  k text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
-- The player-safe copy of each revealed hex. Anyone can read it.
create table if not exists public.hexes_pub (
  k text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
-- Map settings ('cfg') and the party token ('party'). Anyone can read them.
create table if not exists public.meta (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
-- Who counts as a GM. Add yourself in step 5 below.
create table if not exists public.gms (
  user_id uuid primary key references auth.users(id) on delete cascade
);

-- 2. Row Level Security ---------------------------------------------------
alter table public.hexes_gm  enable row level security;
alter table public.hexes_pub enable row level security;
alter table public.meta      enable row level security;
alter table public.gms       enable row level security;

create or replace function public.is_gm() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.gms where user_id = auth.uid());
$$;
revoke all on function public.is_gm() from public;
grant execute on function public.is_gm() to anon, authenticated;

drop policy if exists "gm read"   on public.hexes_gm;
drop policy if exists "gm write"  on public.hexes_gm;
drop policy if exists "all read"  on public.hexes_pub;
drop policy if exists "gm write"  on public.hexes_pub;
drop policy if exists "all read"  on public.meta;
drop policy if exists "gm write"  on public.meta;
drop policy if exists "self read" on public.gms;

create policy "gm read"  on public.hexes_gm  for select to authenticated using (public.is_gm());
create policy "gm write" on public.hexes_gm  for all    to authenticated using (public.is_gm()) with check (public.is_gm());
create policy "all read" on public.hexes_pub for select to anon, authenticated using (true);
create policy "gm write" on public.hexes_pub for all    to authenticated using (public.is_gm()) with check (public.is_gm());
create policy "all read" on public.meta      for select to anon, authenticated using (true);
create policy "gm write" on public.meta      for all    to authenticated using (public.is_gm()) with check (public.is_gm());
create policy "self read" on public.gms      for select to authenticated using (user_id = auth.uid());

-- 3. Table access for the web page (rules above still apply) ---------------
grant usage on schema public to anon, authenticated;
grant select on public.hexes_pub, public.meta to anon;
grant select, insert, update, delete on public.hexes_gm, public.hexes_pub, public.meta to authenticated;
grant select on public.gms to authenticated;

-- 4. Live updates ---------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['hexes_gm','hexes_pub','meta'] loop
    if not exists (select 1 from pg_publication_tables
                   where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;

-- 5. Make yourself the GM -------------------------------------------------
-- First sign in once on the site with "GM sign in" (use your email).
-- Then put your email below, remove the two dashes, and run just this line:
-- insert into public.gms (user_id) select id from auth.users where email = 'you@example.com' on conflict do nothing;
