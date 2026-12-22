# Activity panel: notes for Claude

Admin panel for Komal's women's apps (source in the private repo `komal-srujna/women-apps`, see its CLAUDE.md).
Live at https://komal-srujna.github.io/activity-panel/ (GitHub Pages from `main`, root). Push to `main` to update; the owner just reloads.

## What it is
One static page, `index.html` (plain HTML/CSS/JS, no build). Talks to Supabase `https://mmjqvdtdezvxhcxjmbig.supabase.co`
over its REST API with the publishable key + the signed-in admin's token (password login via `/auth/v1/token`).
Only emails listed in `panel_admins` can read anything (row-level security).

## Views
- **Activity**: KPIs (active now / 30 min, users, new users, lessons, searches with voice share, YouTube time), "Right now" list,
  live feed (polls every 10 s), daily users chart, top lessons / searches / videos, all-users table with per-user history drawer.
  Filters: app, language, period. Event wording lives in `describe()`.
- **Video clips**: YouTube Data API v3 search (key stored in `panel_settings`, shared across computers; local copy in the browser),
  language-aware (adds the language's own name to the query, fetches 25, ranks by declared language / name / script, ✓ badges),
  best-minute guess (matching chapter -> first non-intro chapter -> skip first quarter; 60 s max), automatic category guess
  (`CAT_HINTS`, limited to the chosen app's categories), send/remove clips (`clips` table).
- Login has show/hide password.

## Apps registry
`APPS` near the top of the script: id -> name, short name, `lang`, optional `categories` and `shortVideos`.
Current: `rama-kaithangu` (ml, tabs stitch/other), `pinkypower` (mr, self-care categories, short videos), `beena-koottayi` (ml, selfdefence/rights/safety), `preetipower` (mr, same setup as pinkypower).

## Database setup files (`sql/`, run in Supabase SQL Editor, all re-runnable)
panel_setup.sql -> clips_setup.sql -> pinkypower_setup.sql -> panel_settings.sql; panel_fix_access.sql adds grants + reloads the API schema
(fixes "views not set up" / permission errors).

## Testing approach used so far
A local PostgreSQL with stand-ins for Supabase's `auth.jwt()` and roles (anon/authenticated), a small fake of the REST API that runs each
request as the signed-in user, and Playwright for the browser. YouTube was mocked with fixtures (YouTube isn't reachable from the sandbox).
