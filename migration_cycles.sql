-- ترقية: دورات المصروف (كل دورة بتبدأ من يوم قبض المرتب لحد بداية الدورة اللي بعدها)
-- شغّله مرة واحدة في Supabase > SQL Editor
create table if not exists cycles (
  id bigint generated always as identity primary key,
  start_at timestamptz not null unique,
  created_by text not null default (auth.jwt()->>'email'),
  created_at timestamptz default now()
);
alter table cycles enable row level security;
drop policy if exists "household cycles" on cycles;
create policy "household cycles" on cycles for all to authenticated using (is_allowed()) with check (is_allowed());
alter publication supabase_realtime add table cycles;
