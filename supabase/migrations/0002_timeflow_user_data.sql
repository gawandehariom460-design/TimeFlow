-- TimeFlow browser client data. Every exposed row is tied to its Auth user.
alter table public.tasks add column if not exists category text not null default 'Personal';
alter table public.goals add column if not exists detail text not null default '';
alter table public.goals add column if not exists progress smallint not null default 0 check (progress between 0 and 100);
alter table public.goals add column if not exists color text not null default '#6875e8' check (color ~ '^#[0-9A-Fa-f]{6}$');

create table if not exists public.calendar_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 180),
  category text not null default 'Personal',
  scheduled_date date not null,
  start_time time,
  duration_minutes integer not null default 30 check (duration_minutes between 1 and 1440),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.calendar_events enable row level security;

drop policy if exists owner_all on public.tasks;
create policy owner_all on public.tasks for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists owner_all on public.goals;
create policy owner_all on public.goals for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists calendar_events_owner_all on public.calendar_events;
create policy calendar_events_owner_all on public.calendar_events for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

revoke all on public.tasks, public.goals, public.calendar_events from anon;
grant select, insert, update, delete on public.tasks, public.goals, public.calendar_events to authenticated;

