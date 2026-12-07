-- Primero 가족 공유용 테이블
-- Supabase 대시보드 > SQL Editor 에 통째로 붙여넣고 Run 을 눌러요.

create table if not exists public.records (
  trip text not null,
  k text not null,
  id text not null,
  data jsonb,
  deleted boolean not null default false,
  by text,
  updated_at timestamptz not null default now(),
  primary key (trip, k, id)
);

create index if not exists records_trip_updated on public.records (trip, updated_at);

create or replace function public.records_touch() returns trigger
language plpgsql as $$
begin
  new.updated_at = clock_timestamp();
  return new;
end $$;

drop trigger if exists records_touch on public.records;
create trigger records_touch before insert or update on public.records
for each row execute function public.records_touch();

alter table public.records enable row level security;

-- 같은 가족 코드를 가진 사람만 읽고 쓸 수 있어요
drop policy if exists family_rw on public.records;
create policy family_rw on public.records
for all to anon
using (trip = (current_setting('request.headers', true)::json ->> 'x-trip'))
with check (trip = (current_setting('request.headers', true)::json ->> 'x-trip'));

grant select, insert, update on public.records to anon;
