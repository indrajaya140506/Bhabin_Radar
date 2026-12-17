revoke all on table public.reports from public, anon;

grant select on table public.reports to authenticated;

notify pgrst, 'reload schema';
