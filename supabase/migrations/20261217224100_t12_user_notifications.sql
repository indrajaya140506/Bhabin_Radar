revoke all on table public.notifications from public, anon, authenticated;

grant select on table public.notifications to authenticated;
grant update (is_read) on table public.notifications to authenticated;

create or replace function public.create_user_report_notification()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  notification_title text;
  notification_message text;
begin
  if tg_op = 'INSERT' then
    notification_title := 'Laporan berhasil dikirim';
    notification_message := 'Laporan ' || new.report_number || ' telah diterima.';
  else
    case new.status
      when 'Sedang Diproses' then
        notification_title := 'Laporan sedang diproses';
        notification_message := 'Laporan ' || new.report_number
          || ' telah diverifikasi dan sedang diproses.';
      when 'Dalam Penanganan' then
        notification_title := 'Laporan sedang ditangani';
        notification_message := 'Laporan ' || new.report_number
          || ' sedang ditindaklanjuti petugas.';
      when 'Selesai' then
        notification_title := 'Laporan selesai';
        notification_message := 'Penanganan laporan ' || new.report_number
          || ' telah selesai.';
      when 'Ditolak' then
        notification_title := 'Laporan ditolak';
        notification_message := 'Laporan ' || new.report_number
          || ' tidak dapat diproses. Silakan buka detail laporan untuk melihat statusnya.';
      else
        notification_title := 'Status laporan diperbarui';
        notification_message := 'Status laporan ' || new.report_number
          || ' sekarang: ' || new.status || '.';
    end case;
  end if;

  insert into public.notifications (user_id, report_id, title, message)
  values (
    new.reporter_id,
    new.id,
    notification_title,
    notification_message
  );

  return new;
end;
$$;

revoke all on function public.create_user_report_notification()
  from public, anon, authenticated;

drop trigger if exists notify_user_after_report_insert on public.reports;
create trigger notify_user_after_report_insert
  after insert on public.reports
  for each row
  execute function public.create_user_report_notification();

drop trigger if exists notify_user_after_report_status_update on public.reports;
create trigger notify_user_after_report_status_update
  after update of status on public.reports
  for each row
  when (old.status is distinct from new.status)
  execute function public.create_user_report_notification();

notify pgrst, 'reload schema';
