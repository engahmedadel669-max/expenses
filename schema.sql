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
  kind text not null check (kind in ('income','expense','transfer')),
  amount numeric(12,2) not null check (amount > 0),
  category_id bigint references categories(id) on delete set null,
  note text,
  user_email text not null default (auth.jwt()->>'email'),
  to_email text, -- للتحويل بس: اللي استلم الفلوس (user_email = اللي حوّل)
  created_at timestamptz not null default now(),
  constraint transfer_target check ((kind = 'transfer') = (to_email is not null) and to_email is distinct from user_email)
);

-- دورات المصروف: كل دورة من start_at لحد بداية الدورة اللي بعدها
create table if not exists cycles (
  id bigint generated always as identity primary key,
  start_at timestamptz not null unique,
  created_by text not null default (auth.jwt()->>'email'),
  created_at timestamptz default now()
);

create or replace function is_allowed() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from allowed_users where email = (auth.jwt()->>'email'));
$$;

-- إيميلات أهل البيت (عشان أرصدة كل شخص والتحويلات)
create or replace function household() returns setof text
language sql stable security definer set search_path = public as $$
  select email from allowed_users where is_allowed() order by email;
$$;

alter table allowed_users enable row level security;
alter table categories enable row level security;
alter table transactions enable row level security;
alter table cycles enable row level security;
create policy "household cycles" on cycles for all to authenticated using (is_allowed()) with check (is_allowed());

create policy "own row" on allowed_users for select to authenticated using (email = (auth.jwt()->>'email'));
create policy "household cats" on categories for all to authenticated using (is_allowed()) with check (is_allowed());
create policy "household tx" on transactions for all to authenticated using (is_allowed()) with check (is_allowed());

-- صلاحيات الجداول للمستخدمين اللي سجلوا دخول (RLS فوق هي اللي بتحدد مين يشوف إيه)
grant usage on schema public to authenticated;
grant select, insert, update, delete on allowed_users, categories, transactions, cycles to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant execute on function is_allowed(), household() to authenticated;

alter publication supabase_realtime add table transactions, categories, cycles;

insert into categories (name, color, icon) values
 ('أكل','#16a34a','🍔'),('مواصلات','#2563eb','🚕'),('فواتير','#dc2626','💡'),
 ('بيت','#9333ea','🏠'),('صحة','#0891b2','💊'),('أخرى','#64748b','📦');

-- ضيف إيميلك وإيميل مراتك:
-- insert into allowed_users values ('you@example.com'), ('wife@example.com');
