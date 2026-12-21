-- =====================================================================
--  PinkyPower setup — run once in Supabase → SQL Editor (empty editor).
--  Safe to run again. Changes no existing data.
--
--  Adds a "category" to clips (skin care, hair care, yoga, …) so apps
--  like PinkyPower can group their 1-minute videos.
-- =====================================================================

alter table clips add column if not exists category text;
create index if not exists clips_app_cat_idx on clips (app, category);

-- Make sure the API can use the new column straight away
grant select on clips to anon, authenticated;
grant insert, update, delete on clips to authenticated;
notify pgrst, 'reload schema';

-- Check: should say 1
select count(*) as category_column
from information_schema.columns
where table_schema = 'public' and table_name = 'clips' and column_name = 'category';
