-- Run only against a disposable/local Supabase database after applying migrations.
begin;

do $$
begin
  if not has_table_privilege('authenticated', 'public.reports', 'select')
     or not has_table_privilege('authenticated', 'public.reports', 'insert')
     or not has_table_privilege('authenticated', 'public.reports', 'update') then
    raise exception 'Authenticated role must have report select, insert, and update privileges';
  end if;

  if has_table_privilege('authenticated', 'public.reports', 'delete')
     or has_table_privilege('anon', 'public.reports', 'select')
     or has_table_privilege('anon', 'public.reports', 'insert') then
    raise exception 'Reports must not be deletable or accessible to anon';
  end if;

  if not (
    select relrowsecurity
    from pg_class
    where oid = 'public.reports'::regclass
  ) then
    raise exception 'Reports row-level security must remain enabled';
  end if;
end;
$$;

rollback;
