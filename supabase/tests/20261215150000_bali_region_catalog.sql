-- Run only against a disposable/local Supabase database after applying migrations.
begin;

do $$
begin
  if (select count(*) from public.provinces) <> 1
     or not exists (
       select 1 from public.provinces where id = '51' and name = 'Bali'
     ) then
    raise exception 'Expected the Bali province catalog entry';
  end if;

  if (select count(*) from public.regencies where province_id = '51') <> 9
     or (select count(*) from public.regencies
         where province_id = '51' and administrative_type = 'kabupaten') <> 8
     or (select count(*) from public.regencies
         where province_id = '51' and administrative_type = 'kota') <> 1 then
    raise exception 'Expected 8 regencies and 1 city in Bali';
  end if;

  if (select count(*) from public.districts) <> 57 then
    raise exception 'Expected 57 districts in Bali';
  end if;

  if exists (
    select 1
    from public.districts d
    left join public.regencies r on r.id = d.regency_id
    left join public.provinces p on p.id = r.province_id
    where r.id is null or p.id is null or left(d.id, 4) <> d.regency_id
  ) then
    raise exception 'A district has an invalid province/regency relationship or code';
  end if;

  if exists (
    select 1
    from (values
      ('5101', 5), ('5102', 10), ('5103', 6), ('5104', 7), ('5105', 4),
      ('5106', 4), ('5107', 8), ('5108', 9), ('5171', 4)
    ) expected(regency_id, district_count)
    left join lateral (
      select count(*) as actual_count
      from public.districts d
      where d.regency_id = expected.regency_id
    ) actual on true
    where actual.actual_count <> expected.district_count
  ) then
    raise exception 'District counts do not match the BPS hierarchy';
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'profiles_region_id_districts_fkey'
      and conrelid = 'public.profiles'::regclass
      and confrelid = 'public.districts'::regclass
      and contype = 'f'
      and not convalidated
  ) or not exists (
    select 1 from pg_constraint
    where conname = 'reports_region_id_districts_fkey'
      and conrelid = 'public.reports'::regclass
      and confrelid = 'public.districts'::regclass
      and contype = 'f'
      and not convalidated
  ) then
    raise exception 'Expected NOT VALID region_id foreign keys to districts';
  end if;

  if not exists (
    select 1 from pg_class
    where oid = 'public.provinces'::regclass and relrowsecurity
  ) or not exists (
    select 1 from pg_class
    where oid = 'public.regencies'::regclass and relrowsecurity
  ) or not exists (
    select 1 from pg_class
    where oid = 'public.districts'::regclass and relrowsecurity
  ) then
    raise exception 'RLS must be enabled on all region catalog tables';
  end if;
end;
$$;

set local role authenticated;

do $$
begin
  if (select count(*) from public.provinces) <> 1
     or (select count(*) from public.regencies) <> 9
     or (select count(*) from public.districts) <> 57 then
    raise exception 'Authenticated catalog read policy did not return expected rows';
  end if;

  begin
    insert into public.provinces (id, name) values ('99', 'RLS test');
    raise exception 'Authenticated role unexpectedly inserted a province';
  exception
    when insufficient_privilege then null;
  end;
end;
$$;

reset role;
rollback;
