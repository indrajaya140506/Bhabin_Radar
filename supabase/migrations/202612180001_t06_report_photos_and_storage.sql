-- T06: Mendukung upload foto ke Storage sebelum insert reports dan penyimpanan multi-foto (1-5 foto).

create table if not exists public.report_photos (
  id uuid primary key default gen_random_uuid(),
  report_id uuid not null references public.reports(id) on delete cascade,
  storage_path text not null check (char_length(trim(storage_path)) > 0),
  display_order integer not null check (display_order between 1 and 5),
  created_at timestamptz not null default timezone('utc', now()),
  unique (report_id, display_order)
);

alter table public.report_photos enable row level security;

drop policy if exists "report_photos_select_owner_or_admin" on public.report_photos;
create policy "report_photos_select_owner_or_admin"
  on public.report_photos for select
  to authenticated
  using (
    exists (
      select 1
      from public.reports r
      where r.id = report_id
        and (
          r.reporter_id = auth.uid()
          or public.admin_can_access_report(r.id)
        )
    )
  );

drop policy if exists "report_photos_insert_owner" on public.report_photos;
create policy "report_photos_insert_owner"
  on public.report_photos for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.reports r
      where r.id = report_id
        and r.reporter_id = auth.uid()
    )
  );

-- Izinkan pelapor mengunggah foto ke folder miliknya sendiri:
-- reports/<auth.uid()>/<report_id>/<filename>
-- sebelum baris public.reports dibuat.
drop policy if exists "private_report_media_insert_owner" on storage.objects;
create policy "private_report_media_insert_owner"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'reports'
    and (
      split_part(name, '/', 2) = auth.uid()::text
      or exists (
        select 1
        from public.reports r
        where r.id::text = split_part(name, '/', 2)
          and r.reporter_id = auth.uid()
      )
    )
  );

drop policy if exists "private_report_media_select_owner_or_admin" on storage.objects;
create policy "private_report_media_select_owner_or_admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'bhabin-private-media'
    and split_part(name, '/', 1) = 'reports'
    and (
      exists (
        select 1
        from public.reports r
        where r.id::text = split_part(name, '/', 2)
          and (
            r.reporter_id = auth.uid()
            or public.admin_can_access_report(r.id)
          )
      )
      or exists (
        select 1
        from public.reports r
        where r.id::text = split_part(name, '/', 3)
          and (
            r.reporter_id = auth.uid()
            or public.admin_can_access_report(r.id)
          )
      )
    )
  );
