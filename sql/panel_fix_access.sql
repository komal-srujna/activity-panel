-- =====================================================================
--  Panel access fix — run in Supabase → SQL Editor (empty editor first)
--  Safe to run any number of times. Changes no data.
-- =====================================================================

-- Let signed-in users READ through the API (the "admins only" rules still decide what they see)
grant select on events, panel_admins to authenticated;
grant select on panel_users, panel_daily, panel_new_users,
                panel_lessons_daily, panel_searches_daily, panel_videos_daily to authenticated;

-- Clips: apps read, admins add/remove (again, the rules decide who actually can)
grant select on clips to anon, authenticated;
grant insert, update, delete on clips to authenticated;

-- Apps keep adding events, as before
grant insert on events to anon, authenticated;

-- Tell Supabase's API to pick up the new views now
notify pgrst, 'reload schema';

-- Check: should show 6 views, the clips table and your admin email
select
  (select count(*) from information_schema.views  where table_schema = 'public' and table_name like 'panel_%') as panel_views,
  (select count(*) from information_schema.tables where table_schema = 'public' and table_name = 'clips')       as clips_table,
  (select string_agg(email, ', ') from panel_admins)                                                              as admins;
