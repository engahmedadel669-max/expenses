-- ميزانية لكل تصنيف + مصاريف ثابتة (إضافات بس — مفيش أي مسح أو تعديل للداتا الموجودة)

-- 1) ميزانية التصنيف (فاضية = من غير حد)
alter table categories add column if not exists budget numeric;

-- 2) المصاريف الثابتة (إيجار، نت، كهربا...)
create table if not exists recurring (
  id bigint generated always as identity primary key,
  amount numeric not null check (amount > 0),
  note text,
  category_id bigint references categories(id) on delete set null,
  user_email text not null default (auth.jwt()->>'email'),
  last_added_at timestamptz,
  created_at timestamptz default now()
);
alter table recurring enable row level security;
drop policy if exists "household recurring" on recurring;
create policy "household recurring" on recurring for all to authenticated using (is_allowed()) with check (is_allowed());
grant select, insert, update, delete on recurring to authenticated;
alter publication supabase_realtime add table recurring;
