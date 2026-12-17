-- Run only against a disposable/local Supabase database after applying migrations.
begin;

do $$
begin
  if not has_table_privilege(
    'authenticated',
    'public.notifications',
    'select'
  ) or not has_column_privilege(
    'authenticated',
    'public.notifications',
    'is_read',
    'update'
  ) then
    raise exception 'Authenticated role must read notifications and update is_read';
  end if;

  if has_table_privilege('anon', 'public.notifications', 'select')
     or has_table_privilege('authenticated', 'public.notifications', 'insert')
     or has_table_privilege('authenticated', 'public.notifications', 'delete')
     or has_column_privilege(
       'authenticated',
       'public.notifications',
       'title',
       'update'
     )
     or has_column_privilege(
       'authenticated',
       'public.notifications',
       'user_id',
       'update'
     ) then
    raise exception 'Notification access is broader than owner read/is_read update';
  end if;

  if not (
    select relrowsecurity
    from pg_class
    where oid = 'public.notifications'::regclass
  ) then
    raise exception 'RLS must remain enabled for notifications';
  end if;

  if not exists (
    select 1
    from pg_policy
    where polrelid = 'public.notifications'::regclass
      and polname = 'notifications_select_owner'
  ) or not exists (
    select 1
    from pg_policy
    where polrelid = 'public.notifications'::regclass
      and polname = 'notifications_update_owner'
  ) then
    raise exception 'Owner-only notification RLS policies must remain present';
  end if;

  if not exists (
    select 1
    from pg_trigger
    where tgrelid = 'public.reports'::regclass
      and tgname = 'notify_user_after_report_insert'
      and not tgisinternal
  ) or not exists (
    select 1
    from pg_trigger
    where tgrelid = 'public.reports'::regclass
      and tgname = 'notify_user_after_report_status_update'
      and not tgisinternal
  ) then
    raise exception 'Report insert and status-change notification triggers must exist';
  end if;
end;
$$;

rollback;
