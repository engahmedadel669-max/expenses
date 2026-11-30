-- ترقية قاعدة بيانات موجودة: إضافة التحويلات بين أفراد البيت
-- شغّله مرة واحدة في Supabase > SQL Editor
alter table transactions drop constraint if exists transactions_kind_check;
alter table transactions add constraint transactions_kind_check check (kind in ('income','expense','transfer'));

alter table transactions add column if not exists to_email text;
alter table transactions drop constraint if exists transfer_target;
alter table transactions add constraint transfer_target
  check ((kind = 'transfer') = (to_email is not null) and to_email is distinct from user_email);

create or replace function household() returns setof text
language sql stable security definer set search_path = public as $$
  select email from allowed_users where is_allowed() order by email;
$$;
