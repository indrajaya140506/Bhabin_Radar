revoke all on table public.reports from anon, authenticated;

grant select, insert, update on table public.reports to authenticated;
