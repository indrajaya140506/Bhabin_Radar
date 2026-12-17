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
    or (
      new.image_url is distinct from old.image_url
      and not (
        old.image_url = 'pending://upload'
        and new.image_url like 'reports/%'
      )
    )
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

create or replace function public.attach_report_media(
  p_report_id uuid,
  p_media_url text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Sesi tidak aktif';
  end if;

  if p_media_url is null or trim(p_media_url) = '' then
    raise exception 'Media laporan tidak boleh kosong';
  end if;

  update public.reports
  set image_url = p_media_url
  where id = p_report_id
    and reporter_id = auth.uid()
    and image_url = 'pending://upload';

  if not found then
    raise exception 'Media laporan tidak dapat dikaitkan';
  end if;
end;
$$;

revoke all on function public.attach_report_media(uuid, text) from public;
grant execute on function public.attach_report_media(uuid, text) to authenticated;

notify pgrst, 'reload schema';
