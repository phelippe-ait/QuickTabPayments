# QuickTab Payments — database export

This package contains the QuickTab database schema and demo data. It is the
companion to `QuickTabPayments.zip`.

> **You do not need to import this database to run the submitted app.** The app
> is already configured to use the hosted demo project in `.env.local`. This
> package is provided so the database can be inspected or recreated.

## Contents

| File | Contents |
| --- | --- |
| `01_schema.sql` | Complete schema: tables, enums, functions, triggers, RLS policies, storage buckets, and Realtime setup. |
| `02_auth_users.sql` | Demo `auth.users` + `auth.identities` rows (includes password hashes). |
| `03_app_data.sql` | All `public` schema data: restaurant, menu, tables, orders, payments, refunds, profiles. |
| `quicktab_full.sql` | The three files above concatenated into one script. |
| `DEMO_CREDENTIALS.md` | Demo accounts and passwords. |

## Restore into a new Supabase project

This is a **Supabase** database, not plain PostgreSQL. It expects the
Supabase-managed `auth` and `storage` schemas, the `anon` / `authenticated` /
`service_role` roles, and the `supabase_realtime` publication.

### Option A — one script in the SQL Editor

1. Create a free project at <https://supabase.com>.
2. Open **SQL Editor → New query**.
3. Paste the contents of `quicktab_full.sql`.
4. Run it once.
5. Copy the new project's **Project URL** and **publishable/anon key** into
   `.env.local`:
   ```env
   VITE_SUPABASE_URL=https://<new-ref>.supabase.co
   VITE_SUPABASE_ANON_KEY=<new publishable key>
   VITE_RESTAURANT_SLUG=quicktab-demo-cafe
   ```
6. Restart `npm run dev:all`.

### Option B — `psql`, in order

The order matters: the auth users must exist before the public data that
references them.

```bash
psql "$DATABASE_URL" -f 01_schema.sql
psql "$DATABASE_URL" -f 02_auth_users.sql
psql "$DATABASE_URL" -f 03_app_data.sql
```

For a local Supabase CLI stack, `$DATABASE_URL` is normally:

```text
postgresql://postgres:postgres@127.0.0.1:54322/postgres
```

If `psql` is not installed, install the PostgreSQL client tools (`libpq` on
macOS) or run the files through the Supabase Studio SQL Editor.

## Demo accounts

The exported auth data contains the same demo accounts as the hosted project:

| Role | Email | Password |
| --- | --- | --- |
| Owner | `owner@quicktab.demo` | `owner12345` |
| Manager | `manager@quicktab.demo` | `manager12345` |
| Kitchen | `kitchen@quicktab.demo` | `kitchen12345` |

It also contains the development and test accounts that created the sample
orders. The three accounts above are the ones the reviewer needs.

The customer app works as a guest; no account is required.

## Caveats

- **`02_auth_users.sql` contains password hashes.** Do not publish this package
  or commit it to a public repository.
- The auth rows are tied to the Supabase Auth (GoTrue) schema version that
  produced them. If an import fails after a major Supabase upgrade, create the
  three demo users manually in **Authentication → Users** with the passwords
  above, then run `03_app_data.sql`.
- The export does not include files stored in Supabase Storage (for example,
  images uploaded through the admin UI). Several demo items use the local
  `public/menu/*.jpg` assets; others store absolute Supabase Storage URLs that
  still resolve while the hosted project is online. For a fully self-contained
  restore, export the Storage bucket separately.
- The export contains the `e2e-bistro` test fixture used by Playwright in
  addition to `quicktab-demo-cafe`. It is harmless; the app defaults to
  `quicktab-demo-cafe`.
- The dumps use `--inserts --on-conflict-do-nothing`, so re-running them is
  safe.
