-- Names and administrative codes are transcribed from BPS Bali's
-- Wilayah Kerja Statistik Provinsi Bali 2024 publication.
-- IDs concatenate the province, regency/city, and district codes.
create table if not exists public.provinces (
  id text primary key,
  name text not null unique
);

create table if not exists public.regencies (
  id text primary key,
  province_id text not null references public.provinces(id),
  name text not null,
  administrative_type text not null
    check (administrative_type in ('kabupaten', 'kota')),
  unique (province_id, name)
);

create table if not exists public.districts (
  id text primary key,
  regency_id text not null references public.regencies(id),
  name text not null,
  unique (regency_id, name)
);

insert into public.provinces (id, name)
values ('51', 'Bali')
on conflict (id) do nothing;

insert into public.regencies (id, province_id, name, administrative_type)
values
  ('5101', '51', 'Jembrana', 'kabupaten'),
  ('5102', '51', 'Tabanan', 'kabupaten'),
  ('5103', '51', 'Badung', 'kabupaten'),
  ('5104', '51', 'Gianyar', 'kabupaten'),
  ('5105', '51', 'Klungkung', 'kabupaten'),
  ('5106', '51', 'Bangli', 'kabupaten'),
  ('5107', '51', 'Karang Asem', 'kabupaten'),
  ('5108', '51', 'Buleleng', 'kabupaten'),
  ('5171', '51', 'Denpasar', 'kota')
on conflict (id) do nothing;

insert into public.districts (id, regency_id, name)
values
  ('5101010', '5101', 'Melaya'),
  ('5101020', '5101', 'Negara'),
  ('5101021', '5101', 'Jembrana'),
  ('5101030', '5101', 'Mendoyo'),
  ('5101040', '5101', 'Pekutatan'),
  ('5102010', '5102', 'Selemadeg'),
  ('5102011', '5102', 'Selemadeg Timur'),
  ('5102012', '5102', 'Selemadeg Barat'),
  ('5102020', '5102', 'Kerambitan'),
  ('5102030', '5102', 'Tabanan'),
  ('5102040', '5102', 'Kediri'),
  ('5102050', '5102', 'Marga'),
  ('5102060', '5102', 'Baturiti'),
  ('5102070', '5102', 'Penebel'),
  ('5102080', '5102', 'Pupuan'),
  ('5103010', '5103', 'Kuta Selatan'),
  ('5103020', '5103', 'Kuta'),
  ('5103030', '5103', 'Kuta Utara'),
  ('5103040', '5103', 'Mengwi'),
  ('5103050', '5103', 'Abiansemal'),
  ('5103060', '5103', 'Petang'),
  ('5104010', '5104', 'Sukawati'),
  ('5104020', '5104', 'Blahbatuh'),
  ('5104030', '5104', 'Gianyar'),
  ('5104040', '5104', 'Tampaksiring'),
  ('5104050', '5104', 'Ubud'),
  ('5104060', '5104', 'Tegallalang'),
  ('5104070', '5104', 'Payangan'),
  ('5105010', '5105', 'Nusapenida'),
  ('5105020', '5105', 'Banjarangkan'),
  ('5105030', '5105', 'Klungkung'),
  ('5105040', '5105', 'Dawan'),
  ('5106010', '5106', 'Susut'),
  ('5106020', '5106', 'Bangli'),
  ('5106030', '5106', 'Tembuku'),
  ('5106040', '5106', 'Kintamani'),
  ('5107010', '5107', 'Rendang'),
  ('5107020', '5107', 'Sidemen'),
  ('5107030', '5107', 'Manggis'),
  ('5107040', '5107', 'Karangasem'),
  ('5107050', '5107', 'Abang'),
  ('5107060', '5107', 'Bebandem'),
  ('5107070', '5107', 'Selat'),
  ('5107080', '5107', 'Kubu'),
  ('5108010', '5108', 'Gerokgak'),
  ('5108020', '5108', 'Seririt'),
  ('5108030', '5108', 'Busungbiu'),
  ('5108040', '5108', 'Banjar'),
  ('5108050', '5108', 'Sukasada'),
  ('5108060', '5108', 'Buleleng'),
  ('5108070', '5108', 'Sawan'),
  ('5108080', '5108', 'Kubutambahan'),
  ('5108090', '5108', 'Tejakula'),
  ('5171010', '5171', 'Denpasar Selatan'),
  ('5171020', '5171', 'Denpasar Timur'),
  ('5171030', '5171', 'Denpasar Barat'),
  ('5171031', '5171', 'Denpasar Utara')
on conflict (id) do nothing;

do $$
begin
  if (select count(*) from public.provinces where id = '51' and name = 'Bali') <> 1 then
    raise exception 'Bali province catalog entry is missing or conflicts with existing data';
  end if;

  if (select count(*) from public.regencies where province_id = '51') <> 9 then
    raise exception 'Expected exactly 9 Bali regencies/city';
  end if;

  if (select count(*) from public.districts) <> 57 then
    raise exception 'Expected exactly 57 Bali districts';
  end if;

  if exists (
    select 1
    from public.districts d
    left join public.regencies r on r.id = d.regency_id
    where r.id is null or left(d.id, 4) <> d.regency_id
  ) then
    raise exception 'District catalog contains an invalid parent or administrative code';
  end if;
end;
$$;

create index if not exists regencies_province_id_idx
  on public.regencies (province_id);

create index if not exists districts_regency_id_idx
  on public.districts (regency_id);

create index if not exists profiles_region_id_idx
  on public.profiles (region_id);

create index if not exists reports_region_id_idx
  on public.reports (region_id);

alter table public.profiles
  add constraint profiles_region_id_districts_fkey
  foreign key (region_id) references public.districts(id)
  not valid;

alter table public.reports
  add constraint reports_region_id_districts_fkey
  foreign key (region_id) references public.districts(id)
  not valid;

alter table public.provinces enable row level security;
alter table public.regencies enable row level security;
alter table public.districts enable row level security;

revoke all on table public.provinces, public.regencies, public.districts
  from anon, authenticated;
grant select on table public.provinces, public.regencies, public.districts
  to authenticated;

create policy "provinces_select_authenticated"
  on public.provinces for select
  to authenticated
  using (true);

create policy "regencies_select_authenticated"
  on public.regencies for select
  to authenticated
  using (true);

create policy "districts_select_authenticated"
  on public.districts for select
  to authenticated
  using (true);
