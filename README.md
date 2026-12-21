# Activity panel

Admin panel for the women's apps: രമ കൈത്താങ്ങ് (Rama Kaithangu), पिंकी पॉवर (PinkyPower) and ബീന കൂട്ടായി (Beena Koottayi).

- **Activity**: who is using each app right now, live activity, users and daily charts.
- **Video clips**: search YouTube, pick a 1-minute part, and send it to an app.

Open it at **https://komal-srujna.github.io/activity-panel/** and sign in with your Supabase admin account.
Data is only visible to panel admins (see `panel_admins` in Supabase); this page holds no private keys.

## Database setup files (run once in Supabase → SQL Editor)
1. `sql/panel_setup.sql`
2. `sql/clips_setup.sql`
3. `sql/pinkypower_setup.sql`
4. `sql/panel_settings.sql` (shares the YouTube API key with every computer you sign in on)
5. `sql/panel_fix_access.sql` (if the panel reports a permission problem)
