create or replace function public.admin_can_access_report(target_report_id uuid)
returns boolean
language sql
stable
security definer
set search_path to 'public'
as $$
  select exists (
    select 1
    from public.reports r
    join public.profiles p on p.id = auth.uid()
    where r.id = target_report_id
      and p.id = auth.uid()
      and p.role = 'admin'
      and r.region_id is not null
      and coalesce(p.region_id, p.wilayah_tugas) is not null
      and coalesce(p.region_id, p.wilayah_tugas) = r.region_id
  );
$$;

revoke all on function public.admin_can_access_report(uuid)
  from public, anon;
grant execute on function public.admin_can_access_report(uuid)
  to authenticated;

create or replace function public.admin_update_report_with_follow_up(
  p_report_id uuid,
  p_status text,
  p_notes text
)
returns void
language plpgsql
security invoker
set search_path to 'public'
as $$
declare
  v_admin_id uuid := auth.uid();
  v_notes text := nullif(btrim(coalesce(p_notes, '')), '');
begin
  if v_admin_id is null then
    raise exception 'Sesi Admin tidak valid'
      using errcode = '42501';
  end if;

  if p_status is null or p_status not in (
    'Menunggu Verifikasi',
    'Sedang Diproses',
    'Dalam Penanganan',
    'Selesai',
    'Ditolak'
  ) then
    raise exception 'Status laporan tidak valid'
      using errcode = '22023';
  end if;

  if char_length(coalesce(v_notes, '')) > 1000 then
    raise exception 'Catatan tindak lanjut maksimal 1000 karakter'
      using errcode = '22023';
  end if;

  if p_status = 'Ditolak'
     and (v_notes is null or char_length(v_notes) > 500) then
    raise exception 'Alasan penolakan wajib dan maksimal 500 karakter'
      using errcode = '22023';
  end if;

  update public.reports
  set status = p_status,
      updated_at = timezone('utc', now())
  where id = p_report_id;

  if not found then
    raise exception 'Laporan tidak ditemukan atau tidak dapat diakses'
      using errcode = '42501';
  end if;

  insert into public.report_updates (report_id, admin_id, status, notes)
  values (p_report_id, v_admin_id, p_status, v_notes);
end;
$$;

revoke all on function public.admin_update_report_with_follow_up(uuid, text, text)
  from public, anon;
grant execute on function public.admin_update_report_with_follow_up(uuid, text, text)
  to authenticated;

grant insert on table public.report_updates to authenticated;

notify pgrst, 'reload schema';
