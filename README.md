# TimeFlow

TimeFlow is a responsive planner for tasks, goals, a daily schedule, focus sessions, and weekly progress.

## Account and data security

- Sign-in uses a six-digit email one-time code through Supabase Auth. Users can sign in or create an account with an email address.
- Tasks, goals, and schedule items are stored in Supabase Postgres. Row-level security policies restrict each account to rows with its own user ID.
- The browser uses only a Supabase publishable key (or legacy anon key). Never place a `service_role` key or any secret key in this frontend or GitHub Pages.
- Focus timer state, focus minutes, and appearance preference remain on the current browser, scoped to the signed-in account. They do not sync between devices.

## Connect a Supabase project

1. Create a Supabase project for TimeFlow, or choose a project you are comfortable sharing with this app. Avoid reusing a database that holds unrelated private data unless you intend to.
2. In the Supabase SQL Editor, run `supabase/migrations/0001_timeflow.sql`, then `supabase/migrations/0002_timeflow_user_data.sql`, in that order. The migrations enable row-level security and grant the signed-in role only the table operations it needs.
3. In **Authentication > Providers > Email**, enable email sign-in and email confirmations.
4. In **Authentication > Email Templates**, edit both **Magic Link or OTP** and **Confirm signup** to include `{{ .Token }}` so users receive a six-digit code rather than only a link. A basic template is:

   ```html
   <h2>Your TimeFlow sign-in code</h2>
   <p>Enter this one-time code in TimeFlow: <strong>{{ .Token }}</strong></p>
   ```

5. In **Authentication > URL Configuration**, set the Site URL to `https://gawandehariom460-design.github.io/TimeFlow/`.
6. For reliable email delivery to public users, configure an SMTP provider in Supabase. Supabase's built-in email sender is intended for limited testing and has low sending limits. Consider enabling CAPTCHA in Supabase Auth before inviting a large audience.
7. In the GitHub repository, open **Settings > Secrets and variables > Actions > Variables** and add:
   - `VITE_SUPABASE_URL` - the project's API URL.
   - `VITE_SUPABASE_PUBLISHABLE_KEY` - the `sb_publishable_...` key (or the legacy anon key).
8. Open **Actions > Build TimeFlow** and run the workflow, or push another commit. The Pages site will show the sign-in screen after the deployment includes both variables.

If Supabase credentials are not configured, the site shows a setup screen. If the database migration is missing, sign-in can succeed but the planner will show a database setup error until both migrations have been run.

## Run locally

1. Install Node.js 22 or later.
2. Copy `.env.example` to `.env` and fill in the Supabase project URL and publishable key.
3. Run `npm install`, then `npm run dev`.
4. Open the local URL printed by Vite. Use `npm run build` to create the production files in `dist/`.

## GitHub Pages

The workflow in `.github/workflows/deploy.yml` installs dependencies, builds the site, and deploys the `main` branch. The repository's Pages source must be set to **GitHub Actions**. The live site is `https://gawandehariom460-design.github.io/TimeFlow/`.

## Current limits

TimeFlow currently has no account deletion screen, export flow, reminders, recurring routines, calendar drag-and-drop, or cross-device sync for focus settings. Do not use it to store passwords, payment details, or other information that should not be kept in a personal planner.

