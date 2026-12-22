-- =====================================================================
--  Admin panel setup — run once in Supabase → SQL Editor
--  Safe to run again: every step checks what already exists.
--
--  BEFORE RUNNING: replace  you@example.com  (in step 2) with the email
--  you will use to sign in to the panel.
-- =====================================================================


-- 1) Which app and language each event came from --------------------
alter table events add column if not exists app  text;
alter table events add column if not exists lang text;

-- Events recorded before this change all came from the Malayalam app
update events set app = 'rama-kaithangu', lang = 'ml' where app is null;

-- Phones still running an older APK send no app/lang: treat them as the Malayalam app.
-- (Remove these two defaults once every phone has updated.)
alter table events alter column app  set default 'rama-kaithangu';
alter table events alter column lang set default 'ml';

create index if not exists events_created_idx on events (created_at desc);
create index if not exists events_device_idx  on events (device_id, created_at desc);
create index if not exists events_app_idx     on events (app, created_at desc);


-- 2) Who may READ the data: only panel admins ------------------------
--    (Apps can still only ADD events, as before.)
create table if not exists panel_admins (email text primary key);
alter table panel_admins enable row level security;

drop policy if exists "admin sees own row" on panel_admins;
create policy "admin sees own row" on panel_admins
  for select to authenticated using (email = auth.jwt() ->> 'email');

insert into panel_admins (email) values ('you@example.com')     -- <== YOUR EMAIL HERE
  on conflict do nothing;

drop policy if exists "admins read events" on events;
create policy "admins read events" on events
  for select to authenticated
  using (exists (select 1 from panel_admins a where a.email = auth.jwt() ->> 'email'));


-- 3) Ready-made views the panel reads ---------------------------------
--    security_invoker = the same "admins only" rule applies to the views.

-- One row per phone: first/last activity and what it did last
create or replace view panel_users with (security_invoker = true) as
select
  device_id,
  (array_agg(app    order by created_at desc))[1] as app,
  (array_agg(lang   order by created_at desc))[1] as lang,
  min(created_at)                                  as first_seen,
  max(created_at)                                  as last_seen,
  count(*)                                         as events,
  count(*) filter (where event = 'lesson_play')    as lessons_played,
  count(*) filter (where event = 'lesson_done')    as lessons_done,
  count(*) filter (where event = 'video_open')     as videos_opened,
  count(*) filter (where event in ('search','voice_search')) as searches,
  coalesce(sum(seconds) filter (where event = 'video_return'), 0) as seconds_away,
  (array_agg(event  order by created_at desc))[1] as last_event,
  (array_agg(series order by created_at desc))[1] as last_series,
  (array_agg(lesson order by created_at desc))[1] as last_lesson,
  (array_agg(title  order by created_at desc))[1] as last_title,
  (array_agg(seconds order by created_at desc))[1] as last_seconds
from events
group by device_id;

-- Per day (Indian time) and app
create or replace view panel_daily with (security_invoker = true) as
select
  (created_at at time zone 'Asia/Kolkata')::date   as day,
  app, lang,
  count(distinct device_id)                        as users,
  count(*) filter (where event = 'app_open')       as app_opens,
  count(*) filter (where event = 'lesson_play')    as lessons_played,
  count(*) filter (where event = 'lesson_done')    as lessons_done,
  count(*) filter (where event = 'video_open')     as videos_opened,
  count(*) filter (where event = 'search')         as typed_searches,
  count(*) filter (where event = 'voice_search')   as voice_searches,
  coalesce(sum(seconds) filter (where event = 'video_return'), 0) as seconds_away
from events
group by 1, 2, 3;

-- New users per day and app
create or replace view panel_new_users with (security_invoker = true) as
select (first_seen at time zone 'Asia/Kolkata')::date as day, app, lang, count(*) as new_users
from panel_users
group by 1, 2, 3;

-- Lessons played / completed per day
create or replace view panel_lessons_daily with (security_invoker = true) as
select
  (created_at at time zone 'Asia/Kolkata')::date as day,
  app, lang, category, series, lesson,
  max(title)                                       as title,
  count(*) filter (where event = 'lesson_play')    as plays,
  count(*) filter (where event = 'lesson_done')    as completions,
  count(distinct device_id)                        as users
from events
where event in ('lesson_play', 'lesson_done')
group by 1, 2, 3, 4, 5, 6;

-- What people search for, per day
create or replace view panel_searches_daily with (security_invoker = true) as
select
  (created_at at time zone 'Asia/Kolkata')::date as day,
  app, lang,
  lower(trim(title))                               as query,
  count(*)                                         as times,
  count(*) filter (where event = 'voice_search')   as by_voice,
  count(distinct device_id)                        as users
from events
where event in ('search', 'voice_search') and title is not null
group by 1, 2, 3, 4;

-- YouTube cards and 1-minute clips opened per day
-- (keep the same as the view in clips_setup.sql, so re-running either file gives the same result)
create or replace view panel_videos_daily with (security_invoker = true) as
select
  (created_at at time zone 'Asia/Kolkata')::date as day,
  app, lang, video,
  max(title)                                       as title,
  count(*)                                         as opens,
  count(distinct device_id)                        as users
from events
where event in ('video_open', 'clip_open') and video is not null
group by 1, 2, 3, 4;
