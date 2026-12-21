-- =====================================================================
--  Panel settings — run once in Supabase → SQL Editor (empty editor).
--  Safe to run again. Stores panel settings (such as the YouTube API key)
--  so every computer you sign in on uses them. Only panel admins can
--  read or change them; the apps cannot see this table.
-- =====================================================================

create table if not exists panel_settings (
  key        text primary key,
  value      text not null,
  updated_at timestamptz not null default now()
);

alter table panel_settings enable row level security;

drop policy if exists "admins manage settings" on panel_settings;
create policy "admins manage settings" on panel_settings
  for all to authenticated
  using      (exists (select 1 from panel_admins a where a.email = auth.jwt() ->> 'email'))
  with check (exists (select 1 from panel_admins a where a.email = auth.jwt() ->> 'email'));

revoke all on panel_settings from anon;
grant select, insert, update, delete on panel_settings to authenticated;

notify pgrst, 'reload schema';

-- Check: should say 1
select count(*) as panel_settings_table
from information_schema.tables where table_schema = 'public' and table_name = 'panel_settings';
