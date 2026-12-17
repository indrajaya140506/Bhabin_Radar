-- Run only against a disposable/local Supabase database after applying migrations.
begin;

do $$
begin
  if not has_table_privilege('authenticated', 'public.reports', 'select') then
    raise exception 'Authenticated role must be able to read reports';
  end if;

  if has_table_privilege('anon', 'public.reports', 'select') then
    raise exception 'Anonymous role must not be able to read reports';
  end if;

  if not (
    select relrowsecurity
    from pg_class
    where oid = 'public.reports'::regclass
  ) or not exists (
    select 1
    from pg_policy
    where polrelid = 'public.reports'::regclass
      and polname = 'reports_select_owner'
  ) then
    raise exception 'Owner-scoped report RLS must remain enabled';
  end if;
end;
$$;

rollback;
