-- مصاريف البيت - قاعدة البيانات (Supabase)
create table if not exists allowed_users (email text primary key);

create table if not exists categories (
  id bigint generated always as identity primary key,
  name text not null,
  color text not null default '#4f46e5',
  icon text not null default '🛒',
  created_at timestamptz default now()
);

create table if not exists transactions (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('income','expense')),
  amount numeric(12,2) not null check (amount > 0),
  category_id bigint references categories(id) on delete set null,
  note text,
  user_email text not null default (auth.jwt()->>'email'),
  created_at timestamptz not null default now()
);

create or replace function is_allowed() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from allowed_users where email = (auth.jwt()->>'email'));
$$;

alter table allowed_users enable row level security;
alter table categories enable row level security;
alter table transactions enable row level security;

create policy "own row" on allowed_users for select to authenticated using (email = (auth.jwt()->>'email'));
create policy "household cats" on categories for all to authenticated using (is_allowed()) with check (is_allowed());
create policy "household tx" on transactions for all to authenticated using (is_allowed()) with check (is_allowed());

alter publication supabase_realtime add table transactions, categories;

insert into categories (name, color, icon) values
 ('أكل','#16a34a','🍔'),('مواصلات','#2563eb','🚕'),('فواتير','#dc2626','💡'),
 ('بيت','#9333ea','🏠'),('صحة','#0891b2','💊'),('أخرى','#64748b','📦');

-- ضيف إيميلك وإيميل مراتك:
-- insert into allowed_users values ('you@example.com'), ('wife@example.com');
