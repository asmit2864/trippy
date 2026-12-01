-- Trippy: database setup for Supabase
-- Paste this whole file into Supabase → SQL Editor → New query, then press Run.
-- Before running, replace the two example emails near the bottom with your real ones.

-- 1. Who may use the app: only emails listed here can see or change anything.
create table if not exists public.members (
  email text primary key
);

-- 2. One row per notebook (trip).
create table if not exists public.notebooks (
  id          uuid primary key default gen_random_uuid(),
  place       text not null check (char_length(place) between 1 and 40),
  dates       text check (char_length(dates) <= 40),
  note        text check (char_length(note) <= 300),
  color       text not null default '#cf8f9c' check (color ~* '^#[0-9a-f]{6}$'),
  art         text not null default 'peaks' check (art in ('peaks','hills','sea','palace','flags')),
  created_by  uuid default auth.uid() references auth.users(id) on delete set null,
  created_at  timestamptz not null default now()
);

-- 3. One row per photo. The image file itself lives on Cloudinary; this stores its link.
create table if not exists public.photos (
  id           uuid primary key default gen_random_uuid(),
  notebook_id  uuid not null references public.notebooks(id) on delete cascade,
  src          text not null,
  w            int,
  h            int,
  cap          text not null default 'A new memory' check (char_length(cap) <= 120),
  date         text,
  position     int not null default 0,
  created_by   uuid default auth.uid() references auth.users(id) on delete set null,
  created_at   timestamptz not null default now()
);
create index if not exists photos_notebook_idx on public.photos (notebook_id, position);

-- 4. Helper: is the logged-in person on the members list?
create or replace function public.is_member()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.members
    where lower(email) = lower(auth.jwt() ->> 'email')
  );
$$;

-- 5. Row-level security: lock every table, then allow members only.
alter table public.members   enable row level security;
alter table public.notebooks enable row level security;
alter table public.photos    enable row level security;

drop policy if exists "members see themselves" on public.members;
create policy "members see themselves" on public.members
  for select to authenticated
  using (lower(email) = lower(auth.jwt() ->> 'email'));

drop policy if exists "members manage notebooks" on public.notebooks;
create policy "members manage notebooks" on public.notebooks
  for all to authenticated
  using (public.is_member()) with check (public.is_member());

drop policy if exists "members manage photos" on public.photos;
create policy "members manage photos" on public.photos
  for all to authenticated
  using (public.is_member()) with check (public.is_member());

-- 6. Live updates: changes on one phone show up on the other.
do $$ begin
  alter publication supabase_realtime add table public.notebooks, public.photos;
exception when duplicate_object then null; end $$;

-- 7. Your two emails (change these!).
insert into public.members (email) values
  ('first-person@example.com'),
  ('second-person@example.com')
on conflict do nothing;
