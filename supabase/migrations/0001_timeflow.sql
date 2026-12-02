null,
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


