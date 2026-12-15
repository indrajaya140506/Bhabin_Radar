create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text,
  phone text,
  role text not null default 'user' check (role in ('user', 'admin')),
  photo_url text,
  wilayah_tugas text,
  region_id text,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  report_number text not null unique,
  reporter_id uuid not null references public.profiles(id),
  title text not null check (char_length(title) between 5 and 100),
  category text not null check (char_length(trim(category)) > 0),
  description text not null check (char_length(description) between 20 and 1000),
  image_url text not null check (char_length(trim(image_url)) > 0),
  latitude double precision not null,
  longitude double precision not null check (longitude between -180 and 180),
  location_name text,
  region_id text,
  status text not null default 'Menunggu Verifikasi'
    check (status in (
      'Menunggu Verifikasi',
      'Sedang Diproses',
      'Dalam Penanganan',
      'Selesai',
      'Ditolak'
    )),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  constraint reports_gps_valid check (
    latitude between -90 and 90
    and longitude between -180 and 180
    and not (latitude = 0 and longitude = 0)
  )
);

create table if not exists public.report_updates (
  id uuid primary key default gen_random_uuid(),
  report_id uuid not null references public.reports(id),
  admin_id uuid not null references public.profiles(id),
  status text not null
    check (status in (
      'Menunggu Verifikasi',
      'Sedang Diproses',
      'Dalam Penanganan',
      'Selesai',
      'Ditolak'
    )),
  notes text check (notes is null or char_length(notes) <= 1000),
  evidence_url text,
  created_at timestamptz not null default timezone('utc', now()),
  constraint report_updates_rejection_reason check (
    status <> 'Ditolak'
    or (notes is not null and char_length(notes) between 1 and 500)
  )
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id),
  report_id uuid references public.reports(id),
  title text not null,
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.report_counters (
  counter_date date primary key,
  last_value integer not null check (last_value >= 0)
);

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.email,
    'user'
  )
  on conflict (id) do update
  set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_auth_user();

create or replace function public.generate_report_number()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_date date;
  v_sequence integer;
begin
  v_date := timezone('Asia/Makassar', now())::date;

  insert into public.report_counters(counter_date, last_value)
  values (v_date, 1)
  on conflict (counter_date) do update
  set last_value = public.report_counters.last_value + 1
  returning last_value into v_sequence;

  new.report_number := 'BR-' || to_char(v_date, 'YYYYMMDD') || '-' || lpad(v_sequence::text, 4, '0');
  return new;
end;
$$;

drop trigger if exists set_report_number on public.reports;
create trigger set_report_number
  before insert on public.reports
  for each row execute function public.generate_report_number();

create or replace function public.prevent_report_mutation()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (
    new.report_number is distinct from old.report_number
    or new.reporter_id is distinct from old.reporter_id
    or new.title is distinct from old.title
    or new.category is distinct from old.category
    or new.description is distinct from old.description
    or new.image_url is distinct from old.image_url
    or new.latitude is distinct from old.latitude
    or new.longitude is distinct from old.longitude
    or new.location_name is distinct from old.location_name
    or new.region_id is distinct from old.region_id
    or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Laporan yang sudah dikirim tidak dapat diubah';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_report_fields on public.reports;
create trigger protect_report_fields
  before update on public.reports
  for each row execute function public.prevent_report_mutation();

create or replace function public.prevent_profile_access_field_mutation()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (
    new.id is distinct from old.id
    or new.email is distinct from old.email
    or new.role is distinct from old.role
    or new.wilayah_tugas is distinct from old.wilayah_tugas
    or new.region_id is distinct from old.region_id
    or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Role dan wilayah tugas hanya dapat diubah melalui mekanisme pengelola sistem';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_profile_access_fields on public.profiles;
create trigger protect_profile_access_fields
  before update on public.profiles
  for each row execute function public.prevent_profile_access_field_mutation();

create or replace function public.prevent_notification_mutation()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (
    new.user_id is distinct from old.user_id
    or new.report_id is distinct from old.report_id
    or new.title is distinct from old.title
    or new.message is distinct from old.message
    or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Isi notifikasi tidak dapat diubah';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_notification_fields on public.notifications;
create trigger protect_notification_fields
  before update on public.notifications
  for each row execute function public.prevent_notification_mutation();

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

create or replace function public.admin_can_access_report(target_report_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.reports r
    join public.profiles p on p.id = auth.uid()
    where r.id = target_report_id
      and p.role = 'admin'
      and p.wilayah_tugas is not null
      and r.region_id is not null
      and p.wilayah_tugas = r.region_id
  );
$$;

alter table public.profiles enable row level security;
alter table public.reports enable row level security;
alter table public.report_updates enable row level security;
alter table public.notifications enable row level security;
alter table public.report_counters enable row level security;

drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

drop policy if exists "reports_select_owner" on public.reports;
create policy "reports_select_owner"
  on public.reports for select
  to authenticated
  using (
    reporter_id = auth.uid()
    or public.admin_can_access_report(id)
  );

drop policy if exists "reports_insert_owner" on public.reports;
create policy "reports_insert_owner"
  on public.reports for insert
  to authenticated
  with check (
    reporter_id = auth.uid()
    and status = 'Menunggu Verifikasi'
  );

drop policy if exists "reports_update_admin_region" on public.reports;
create policy "reports_update_admin_region"
  on public.reports for update
  to authenticated
  using (public.admin_can_access_report(id))
  with check (public.admin_can_access_report(id));

drop policy if exists "updates_select_owner_or_admin" on public.report_updates;
create policy "updates_select_owner_or_admin"
  on public.report_updates for select
  to authenticated
  using (
    exists (
      select 1
      from public.reports r
      where r.id = report_id
        and r.reporter_id = auth.uid()
    )
    or public.admin_can_access_report(report_id)
  );

drop policy if exists "updates_insert_admin_region" on public.report_updates;
create policy "updates_insert_admin_region"
  on public.report_updates for insert
  to authenticated
  with check (
    admin_id = auth.uid()
    and public.admin_can_access_report(report_id)
  );

drop policy if exists "notifications_select_owner" on public.notifications;
create policy "notifications_select_owner"
  on public.notifications for select
  to authenticated
  using (user_id = auth.uid());

drop policy if exists "notifications_update_owner" on public.notifications;
create policy "notifications_update_owner"
  on public.notifications for update
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

insert into storage.buckets (id, name, public)
values ('bhabin-private-media', 'bhabin-private-media', false)
on conflict (id) do update set public = false;

drop policy if exists "private_profile_media_select_own" on storage.objects;
create policy "private_profile_media_select_own"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'profiles'
    and split_part(name, '/', 2) = auth.uid()::text
  );

drop policy if exists "private_profile_media_insert_own" on storage.objects;
create policy "private_profile_media_insert_own"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'profiles'
    and split_part(name, '/', 2) = auth.uid()::text
  );

drop policy if exists "private_report_media_select_owner_or_admin" on storage.objects;
create policy "private_report_media_select_owner_or_admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'reports'
    and exists (
      select 1
      from public.reports r
      where r.id::text = split_part(name, '/', 2)
        and (
          r.reporter_id = auth.uid()
          or public.admin_can_access_report(r.id)
        )
    )
  );

drop policy if exists "private_report_media_insert_owner" on storage.objects;
create policy "private_report_media_insert_owner"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'reports'
    and exists (
      select 1
      from public.reports r
      where r.id::text = split_part(name, '/', 2)
        and r.reporter_id = auth.uid()
    )
  );

drop policy if exists "private_update_media_select_owner_or_admin" on storage.objects;
create policy "private_update_media_select_owner_or_admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'updates'
    and exists (
      select 1
      from public.reports r
      where r.id::text = split_part(name, '/', 2)
        and (
          r.reporter_id = auth.uid()
          or public.admin_can_access_report(r.id)
        )
    )
  );

drop policy if exists "private_update_media_insert_admin" on storage.objects;
create policy "private_update_media_insert_admin"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'updates'
    and exists (
      select 1
      from public.reports r
      where r.id::text = split_part(name, '/', 2)
        and public.admin_can_access_report(r.id)
    )
  );
