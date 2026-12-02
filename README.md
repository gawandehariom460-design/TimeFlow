# TimeFlow

**TimeFlow** is a responsive personal day planner for tasks, schedules, focus sessions, goals, and a weekly progress view.

## What works now

- Add, edit, complete, and delete tasks; filter by status and search task names.
- Choose a date for each task and navigate the planner by day.
- Track a 25-minute focus session; the timer resumes from its saved end time after a refresh.
- Create goals and update their progress.
- Review task completion and planned time in the dashboard and Insights page.
- Switch between light and dark appearance.
- Install the site as a PWA; static app files can be cached for offline launch.

Tasks, goals, appearance, and timer state are stored **in this browser on this device**. They are not uploaded or synced. The app has no sign-in or shared accounts, so do not use it to store information that must be private from other people who use this browser profile.

## Run locally

1. Install Node.js 20 or later.
2. In PowerShell, open this folder and run `npm ci`.
3. Run `npm run dev` and keep that terminal open while using the app.
4. Open the `Local` URL Vite prints. Use the exact port shown (usually 5173).
5. Run `npm run build` to verify and create the production site in `dist/`.

## GitHub Pages

The workflow at `.github/workflows/deploy.yml` builds and deploys the `main` branch. It uses the lockfile and needs no Supabase secrets. In the repository, set **Settings > Pages > Build and deployment > Source > GitHub Actions**. Push this project to the `main` branch; each push then publishes the latest build. The site URL follows `https://<account>.github.io/<repository>/.`

## Supabase

`supabase/migrations/0001_timeflow.sql` is a starter database schema with row-level security. It is **not connected to the current app**. The `.env.example` values are placeholders; there is no authentication or remote sync until the Supabase client, sign-in flow, and data services are implemented and configured.

## Current limits

Recurring routines, calendar drag-and-drop, reminders, notification delivery, CSV/JSON export, and detailed analytics are not implemented. The planner schedules tasks by date and time; it does not yet detect overlapping time blocks. The weekly chart summarizes completed tasks, not hours tracked.

