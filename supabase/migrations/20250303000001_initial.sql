-- Forb: profiles (synced from auth.users) and vibe state per user

-- Profile: one row per authenticated user
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  is_linked boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Vibe state: thriving or cooked, updated from app or future backend logic
create table if not exists public.vibe_state (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  vibe text not null check (vibe in ('thriving', 'cooked')) default 'thriving',
  updated_at timestamptz not null default now(),
  unique(user_id)
);

-- Create profile on sign up
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, is_linked)
  values (new.id, false);
  insert into public.vibe_state (user_id, vibe)
  values (new.id, 'thriving');
  return new;
end;
$$ language plpgsql security definer;

create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- RLS
alter table public.profiles enable row level security;
alter table public.vibe_state enable row level security;

-- Users can read/update only their own profile
create policy "Users can read own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- Users can read/update only their own vibe_state
create policy "Users can read own vibe_state"
  on public.vibe_state for select
  using (auth.uid() = user_id);

create policy "Users can update own vibe_state"
  on public.vibe_state for update
  using (auth.uid() = user_id);

create policy "Users can insert own vibe_state"
  on public.vibe_state for insert
  with check (auth.uid() = user_id);

-- Optional: allow anon to insert profile/vibe for anonymous sign-in (Supabase supports anonymous auth)
-- If you use anonymous sign-in, the trigger above still creates the profile; anon just needs read/update.
create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);
