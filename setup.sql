-- Фаза 0: тестовая таблица для проверки «регистрация → запись в базу».
-- Выполнить один раз: Supabase → SQL Editor → New query → вставить → Run.

create table if not exists public.phase0_checks (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  isp         text,          -- провайдер, который указал тестировщик
  host        text,          -- на каком хостинге открыта страница
  note        text,
  created_at  timestamptz not null default now()
);

-- Row Level Security: каждый пользователь видит и создаёт только свои записи.
-- Это та же модель «личных аккаунтов», что будет в настоящем приложении.
alter table public.phase0_checks enable row level security;

drop policy if exists "own rows: select" on public.phase0_checks;
create policy "own rows: select" on public.phase0_checks
  for select to authenticated using (user_id = auth.uid());

drop policy if exists "own rows: insert" on public.phase0_checks;
create policy "own rows: insert" on public.phase0_checks
  for insert to authenticated with check (user_id = auth.uid());

-- После фазы 0 таблицу можно удалить:
-- drop table public.phase0_checks;
