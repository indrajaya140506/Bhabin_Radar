create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, phone, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.email,
    new.raw_user_meta_data->>'phone',
    'user'
  );
  return new;
end;
$$;

create or replace function public.prevent_profile_access_field_mutation()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if (
    new.id is distinct from old.id
    or (
      new.email is distinct from old.email
      and current_setting('app.auth_email_sync', true) is distinct from 'true'
    )
    or new.role is distinct from old.role
    or new.wilayah_tugas is distinct from old.wilayah_tugas
    or new.region_id is distinct from old.region_id
    or new.created_at is distinct from old.created_at
  ) then
    raise exception 'Perubahan email, role, dan wilayah harus melalui mekanisme resmi';
  end if;
  return new;
end;
$$;

create or replace function public.sync_auth_user_email_to_profile()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform set_config('app.auth_email_sync', 'true', true);
  update public.profiles
  set email = new.email
  where id = new.id;
  return new;
end;
$$;

drop trigger if exists on_auth_user_email_changed on auth.users;
create trigger on_auth_user_email_changed
  after update of email on auth.users
  for each row
  when (new.email is distinct from old.email)
  execute function public.sync_auth_user_email_to_profile();
