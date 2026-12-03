create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  timezone text not null default 'Asia/Kolkata',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  color text not null default '#6875e8',
  created_at timestamptz not null default now(),
  unique(user_id, name)
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 180),
  description text not null default '',
  category_id uuid references public.categories(id) on delete set null,
  priority text not null default 'Medium' check (priority in ('Low','Medium','High','Urgent')),
  status text not null default 'Pending' check (status in ('Pending','In progress','Completed','Cancelled')),
  scheduled_date date,
  start_time time,
  estimated_minutes integer not null default 30 check (estimated_minutes between 1 and 1440),
  actual_minutes integer not null default 0 check (actual_minutes >= 0),
  due_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists tasks_user_date_idx on public.tasks(user_id, scheduled_date);
create index if not exists tasks_user_status_idx on public.tasks(user_id, status);

create table if not exists public.goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 180),
  description text not null default '',
  status text not null default 'Active' check(status in ('Active','Completed','Archived')),
  target_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.goal_milestones (
  id uuid primary key default gen_random_uuid(),
  goal_id uuid not null references public.goals(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  completed_at timestamptz,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);
create table if not exists public.schedules (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text not null default '',
  category_id uuid references public.categories(id) on delete set null,
  task_id uuid references public.tasks(id) on delete set null,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status text not null default 'Planned',
  created_at timestamptz not null default now(),
  check(ends_at > starts_at)
);
create index if not exists schedules_user_start_idx on public.schedules(user_id, starts_at);

create table if not exists public.focus_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete set null,
  started_at timestamptz not null,
  ended_at timestamptz not null,
  duration_seconds integer not null check(duration_seconds > 0),
  created_at timestamptz not null default now(),
  check(ended_at > started_at)
);
create table if not exists public.time_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  started_at timestamptz not null,
  ended_at timestamptz not null,
  note text not null default '',
  created_at timestamptz not null default now(),
  check(ended_at > started_at)
);
create table if not exists public.daily_reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  review_date date not null,
  reflection text not null default '',
  tomorrow_priority text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, review_date)
);
create table if not exists public.user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  timezone text not null default 'Asia/Kolkata',
  time_format text not null default '24h' check(time_format in ('12h','24h')),
  week_starts_on smallint not null default 1 check(week_starts_on between 0 and 6),
  dark_mode boolean not null default false,
  focus_minutes integer not null default 25 check(focus_minutes between 1 and 180),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.tasks enable row level security;
alter table public.goals enable row level security;
alter table public.goal_milestones enable row level security;
alter table public.schedules enable row level security;
alter table public.focus_sessions enable row level security;
alter table public.time_logs enable row level security;
alter table public.daily_reviews enable row level security;
alter table public.user_settings enable row level security;

do $$ declare t text; begin
  foreach t in array array['categories','tasks','goals','goal_milestones','schedules','focus_sessions','time_logs','daily_reviews'] loop
    execute format('drop policy if exists owner_all on public.%I',t);
    execute format('create policy owner_all on public.%I for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()))',t);
  end loop;
end $$;
drop policy if exists profile_owner on public.profiles;
create policy profile_owner on public.profiles for all to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));
drop policy if exists settings_owner on public.user_settings;
create policy settings_owner on public.user_settings for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));



