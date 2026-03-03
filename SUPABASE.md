# Supabase backend for Forb

## 1. Create a Supabase project

1. Go to [database.new](https://database.new) or [Supabase Dashboard](https://supabase.com/dashboard) and create a project.
2. In **Authentication** → **Providers**, enable **Anonymous sign-ins** (so the app can sign in without email).
3. In **SQL Editor**, run the migration: open `supabase/migrations/20250303000001_initial.sql` from this repo and paste its contents into a new query, then run it. This creates `profiles` and `vibe_state` tables and RLS policies.

## 2. Add Supabase to the iOS app

The project already references the Supabase Swift package. If Xcode prompts to resolve packages, choose **Resolve Package Versions**. The **Supabase** product is linked to the Forb target.

If the package is missing: **File** → **Add Package Dependencies...** → `https://github.com/supabase/supabase-swift` → add **Supabase** to the Forb target.

## 3. Configure URL and key

In Xcode, select the **Forb** target → **Build Settings** → search for **Info.plist** or add to **Info** tab:

- **SUPABASE_URL** = your project URL (e.g. `https://xxxx.supabase.co`)
- **SUPABASE_ANON_KEY** = your project's anon (publishable) key

Find both in Supabase: **Project Settings** → **API** (Project URL and anon public key).

To add in Info: open the **Info** tab for the Forb target, under **Custom iOS Target Properties** click **+**, add key `SUPABASE_URL` (String) and `SUPABASE_ANON_KEY` (String) with your values.

## 4. Behaviour

- On launch, if Supabase is configured, the app signs in anonymously (if needed), then fetches `profiles` and `vibe_state` and updates local state.
- When the user links bank, disconnects, or when vibe changes, the app updates Supabase so state syncs across devices.
- Tables: `profiles` (id, is_linked, updated_at), `vibe_state` (user_id, vibe, updated_at). RLS limits access to the current user's rows.

## 5. Optional: run migrations with Supabase CLI

From the project root:

```bash
npx supabase link --project-ref YOUR_PROJECT_REF
npx supabase db push
```

Get `YOUR_PROJECT_REF` from the project URL (e.g. `https://abcdefgh.supabase.co` → ref is `abcdefgh`).
