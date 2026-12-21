-- =====================================================================
--  Video clips setup — run once in Supabase → SQL Editor
--  (after panel_setup.sql). Safe to run again.
--
--  Clips you send from the panel are stored here. Each app reads only
--  its own clips; only panel admins can add or remove them.
-- =====================================================================

create table if not exists clips (
  id          bigint generated always as identity primary key,
  app         text    not null,                       -- which app shows it, e.g. 'rama-kaithangu'
  tab         text    not null default 'stitch' check (tab in ('stitch', 'other')),
  video_id    text    not null,                       -- YouTube video id
  title       text    not null,                       -- title shown in the app
  channel     text,
  start_s     int     not null check (start_s >= 0),  -- clip start, seconds
  end_s       int     not null,                       -- clip end, seconds
  query       text,                                   -- the search that found it
  active      boolean not null default true,
  created_at  timestamptz not null default now(),
  check (end_s > start_s)
);
create index if not exists clips_app_idx on clips (app, active, created_at desc);

alter table clips enable row level security;

-- Apps (and anyone with the app's key) may read clips that are switched on
drop policy if exists "apps read active clips" on clips;
create policy "apps read active clips" on clips
  for select to anon, authenticated using (active);

-- Panel admins may add, change and remove clips
drop policy if exists "admins manage clips" on clips;
create policy "admins manage clips" on clips
  for all to authenticated
  using      (exists (select 1 from panel_admins a where a.email = auth.jwt() ->> 'email'))
  with check (exists (select 1 from panel_admins a where a.email = auth.jwt() ->> 'email'));

-- Count clips watched in the panel's "YouTube cards opened" list too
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
