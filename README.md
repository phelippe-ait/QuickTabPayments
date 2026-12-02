# QuickTab Payments

QuickTab is a scan-to-order QR food pickup platform designed for cafés and takeaway restaurants.

Customers scan a physical QR code and open the restaurant's menu directly in their browser. They can browse the live menu, place an order at their table, pay with Stripe (test mode by default), and track its progress without downloading a mobile application.

QuickTab is designed as a tool for individual restaurants rather than a marketplace. Each restaurant can have its own website and table-level QR codes.

## Submission quick start

This ZIP is the complete runnable application. It includes a preconfigured
`.env.local`, the demo account list (`DEMO_CREDENTIALS.md`), and the database
export files (`supabase/auth_data.sql`, `supabase/public_data.sql`). The
companion `QuickTabPayments-database.zip` contains the schema and demo data in
a restore-ready layout.

### 1. Install Node.js

Install **Node.js 22.12 or newer** (LTS recommended) and npm. Check the
versions:

```bash
node -v
npm -v
```

### 2. Install dependencies

From the project folder:

```bash
npm ci
```

`npm install` also works, but `npm ci` reproduces the exact dependency versions
used for the submission.

### 3. Start the app

```bash
npm run dev:all
```

Vite prints the local URL, normally <http://localhost:5173/>. Open it in a
browser.

### 4. Sign in (optional)

Open <http://localhost:5173/admin> and use one of the accounts in
`DEMO_CREDENTIALS.md`. The customer app works as a guest, so you can browse,
order, and track an order without signing in.

### Card payments (test mode)

Card checkout is fully implemented. To complete a test payment locally, open a
second terminal and run:

```bash
npm run dev:stripe
```

Leave it running, then pay with `4242 4242 4242 4242`, any future expiry, and
any CVC.

**No Stripe account or login is required.** The command uses the test-mode
secret key in `.env.local` and forwards Stripe events to the local API. If the
global Stripe CLI is not installed it downloads it through `npx`. It also
refreshes `STRIPE_WEBHOOK_SECRET` in `.env.local`; if `npm run dev:all` was
already running, restart it once so the API loads the current secret.

Without `npm run dev:stripe`, checkout still mounts the card form and creates
the order, but the order stays **pending** because Stripe cannot confirm the
payment. The rest of the app (menu, cart, admin, staff, order creation) works
without it. See "Stripe payments" below for the details.

### Database

The app is preconfigured to use the hosted demo database in `.env.local`, so
**no database import is required to run it**. The companion
`QuickTabPayments-database.zip` contains the schema and demo data for review,
or for restoring the project into a new Supabase project. See
[Database setup](#database-setup) below.

### Keeping the demo database online

The hosted Supabase project is on the free plan and pauses after about a week
of inactivity. A scheduled GitHub Action pings it every two days. If the app
shows connection errors before that runs, the project owner must unpause it in
the Supabase dashboard. Only the project owner can do that.

GitHub disables scheduled workflows after roughly 60 days of repository
inactivity. If grading may happen later than that, the project owner can run
the workflow manually from the Actions tab or use a free uptime monitor to
request the Supabase REST endpoint every few minutes.

### GitHub

The GitHub repository is not part of this submission. If you received the
project through GitHub instead of the submission ZIP, `.env.local` and
`DEMO_CREDENTIALS.md` are **not** included: they are git-ignored on purpose.
Ask the author for those files.

## Project Goals

- Provide a simple QR-based ordering experience.
- Allow customers to browse a restaurant menu from their phone.
- Support table-based ordering and live order-status tracking.
- Give individual restaurants their own ordering experience.
- Reduce the friction of app downloads for customers.

## Technology Stack

| Layer | Technology |
| --- | --- |
| Frontend | React + TypeScript |
| Build Tool | Vite |
| CSS Framework | Tailwind CSS |
| Backend & Database | Supabase (PostgreSQL) |
| Authentication | Supabase Auth |
| Real-Time Communication | Supabase Realtime |
| Payment Processing | Stripe Elements + serverless PaymentIntents/webhooks (test mode) |
| QR Code Generation | node-qrcode |
| Component Library | shadcn/ui for net-new Phase 5+ components; hand-rolled `src/shared/ui` elsewhere |
| Hosting & Deployment | Vercel |
| Unit Testing | Vitest |
| End-to-End Testing | Playwright (customer smoke + gated payment lifecycle) |

## Getting Started

### Prerequisites

QuickTab uses Vite 8, React 19, and TypeScript 6, which require a recent Node.js
release. Install **Node.js 22.12 or newer** (the current LTS line or above is
recommended) along with npm. The repository includes an `.nvmrc` pinned to
Node 22 if you use nvm.

Check your versions with:

```bash
node -v
npm -v
```

The default setup only needs Node.js and an internet connection. Docker and the
Supabase CLI are **optional** and are only needed if you want to create your own
local database instead of using the hosted demo project.

### Installation

If you received the project as a folder or ZIP, open a terminal in that folder.

If you are cloning from GitHub:

```bash
git clone https://github.com/phelippe-ait/QuickTabPayments.git
cd QuickTabPayments
```

Install dependencies with the committed lockfile:

```bash
npm ci
```

`npm install` also works, but `npm ci` reproduces the exact dependency versions
used for the submission.

### Run the development server

Start the Vite development server:

```bash
npm run dev
```

Vite will display the local development URL in the terminal, normally:

```text
http://localhost:5173/
```

Vite includes its own development server and Hot Module Replacement (HMR), so
the project does not require the VS Code Live Server extension.

### Demo accounts

The demo Supabase project has three staff accounts. The passwords are in
`DEMO_CREDENTIALS.md` (included with the submission, excluded from Git).

| Role | Email | Where to use it |
| --- | --- | --- |
| Owner | `owner@quicktab.demo` | Full `/admin` access, plus `/staff` |
| Manager | `manager@quicktab.demo` | Full `/admin` access, plus `/staff`. Cannot manage owners or managers. |
| Kitchen | `kitchen@quicktab.demo` | `/staff` only, limited to the kitchen board and order history |
| Staff | created by an owner/manager | Full `/staff` access; no `/admin` or role management |

The customer app works as a guest, so the reviewer can test the menu, cart,
checkout (when Stripe test keys are configured), and guest tracking without
signing in.

`/staff` has its own sign-in screen. Staff accounts are created by an owner or
manager; signed-in users without an active membership see a no-access state.
Owners can grant every role. Managers can only add/manage staff and kitchen
accounts. Kitchen and staff accounts cannot manage roles.

### Routes

The app serves several surfaces from the same build:

| Route | App |
| --- | --- |
| `/` | Customer app (browse, order, track) |
| `/order/:orderNumber?token=…` | Public guest order tracking |
| `/staff` | Staff dashboard (auth + role gated) |
| `/admin` | Admin dashboard |

Useful things to try:

- Open `/` and place an order with a name and notes, then pay with Stripe test
  card `4242 4242 4242 4242` (when Stripe test keys are configured).
- Open the tracking page from the order confirmation.
- Sign in at `/admin` as the owner and edit a menu item, a table, or the
  restaurant settings.
- Sign in as the kitchen account and use `/staff` or `/admin/orders` to move an
  order through its statuses.
- In `/staff`, open **New order** to take a counter or table order on a guest's
  behalf. Choose a table (or leave it as a counter order), add items, and send
  it straight to the kitchen.
- Open Admin → Tables and use a QR code, or open
  `/?r=quicktab-demo-cafe&t=<table-token>` directly to simulate a table scan.

## Available Scripts

```bash
npm run dev         # Start the Vite SPA only
npm run dev:api     # Start the local /api runner on 127.0.0.1:3001
npm run dev:all     # Start Vite + the local /api runner together
npm run dev:stripe  # Forward Stripe webhooks to the local API
npm run build       # Build the application for production
npm run preview     # Preview the production build locally
npm run lint        # Run ESLint
npm run test        # Run the unit/integration test suite once
npm run test:watch  # Re-run tests on change while developing
npm run test:e2e    # Run Playwright end-to-end tests
npm run db:bundle   # Regenerate supabase/schema.sql from the migrations
npm run db:export   # Export the hosted database data (see Database setup)
```

## Environment Variables

The submission folder already contains `.env.local` with the hosted demo
project values. `.env.local` is git-ignored and is never committed.

If you need to recreate it, copy the example file:

```bash
cp .env.example .env.local
```

and fill in the values:

```env
VITE_SUPABASE_URL=https://<project-ref>.supabase.co
VITE_SUPABASE_ANON_KEY=<publishable / anon key>
VITE_RESTAURANT_SLUG=quicktab-demo-cafe
```

Both values are under **Project Settings → API Keys** in the Supabase dashboard.
Only the publishable/anon key belongs in the browser — Row Level Security
protects the data. Never put the `service_role`/secret key in a `VITE_`
variable.

Set `VITE_SUPABASE_URL` to the bare project origin
(`https://<project-ref>.supabase.co`) — no trailing slash and no `/rest/v1`
path, or the client will build invalid request URLs.

`VITE_RESTAURANT_SLUG=quicktab-demo-cafe` is a development-only fallback used
when the app is opened without `?r=&t=` QR params. Remove it to require a table
QR scan. It is also used by the staff dashboard to find the demo restaurant.

### Local Supabase values

If you run the Supabase CLI locally, replace the hosted values with the local
ones printed by `npx supabase status`:

```env
VITE_SUPABASE_URL=http://127.0.0.1:54321
VITE_SUPABASE_ANON_KEY=<local publishable / anon key>
VITE_RESTAURANT_SLUG=quicktab-demo-cafe
```

Restart `npm run dev` after changing `.env.local`; Vite only reads environment
variables at startup.

### Stripe payments (Phase 6)

The customer checkout uses Stripe Elements and the `/api` serverless functions.
Add to `.env.local` (and to Vercel → Environment Variables for deploys):

```env
VITE_STRIPE_PUBLISHABLE_KEY=pk_test_...   # bundled, safe in the browser
STRIPE_SECRET_KEY=sk_test_...             # server only
STRIPE_WEBHOOK_SECRET=whsec_...           # refreshed by `npm run dev:stripe`
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<publishable / anon key>
SUPABASE_SERVICE_ROLE_KEY=<service_role key>  # server only, bypasses RLS
```

The Vite dev server does not run `/api` functions. `npm run dev:all` starts
both Vite and a small local API runner (`scripts/dev-api.ts`) that mounts the
same handlers on `http://127.0.0.1:3001`. No Vercel login is needed for local
development; `npm run dev:api:vercel` is available if you specifically want to
test through `vercel dev`.

Start the app and the local API in one terminal:

```bash
npm run dev:all
```

Then forward Stripe test-mode webhooks in a second terminal:

```bash
npm run dev:stripe
```

`dev:stripe` reads `STRIPE_SECRET_KEY` from `.env.local`, uses the global
`stripe` CLI when it is installed (otherwise it runs `npx -y @stripe/cli`),
refreshes `STRIPE_WEBHOOK_SECRET` in `.env.local`, and forwards
`payment_intent.succeeded`, `payment_intent.payment_failed`, and
`charge.refunded` to `http://127.0.0.1:3001/api/webhooks/stripe`. No Stripe
login or account is needed; the included key is test mode. If `dev:all` was
already running when the secret was refreshed, restart it once.

The manual equivalent is:

```bash
stripe listen --api-key "$(grep '^STRIPE_SECRET_KEY=' .env.local | cut -d= -f2)" \
  --forward-to http://127.0.0.1:3001/api/webhooks/stripe \
  --events payment_intent.succeeded,payment_intent.payment_failed,charge.refunded
```

If `VITE_STRIPE_PUBLISHABLE_KEY` is empty, checkout shows an honest
"Payments are not configured" notice instead of a fake payment form. See
`docs/PAYMENTS_API_CONTRACT.md` for request/response shapes and the order ↔
payment status mapping.

## Authentication setup

The hosted demo project is already set up for email/password sign-in, and the
demo accounts are email-confirmed. No dashboard changes are needed for the
normal reviewer path. Google OAuth is optional; configure the URL settings
below only if you want to use it.

For a **new** Supabase project:

1. Enable **Authentication → Providers → Email**. For local development you can
   switch **Confirm email** off to skip the confirmation step.
2. Set **Authentication → URL Configuration → Site URL** to
   `http://localhost:5173` and add `http://localhost:5173/**` to the Redirect
   URLs.
3. Run the database schema and import the demo data (see
   [Database setup](#database-setup)).
4. Social login (optional): enable **Google** under Providers. Its OAuth
   redirect URI must be
   `https://<project-ref>.supabase.co/auth/v1/callback`.

In the customer app **Google and email/password** are the supported sign-in
methods. Email/password is sufficient for the reviewer; Google OAuth requires
additional URL/provider configuration and is not required for the demo.

## QR scanning contract

Every table QR code encodes:

```text
{origin}/?r={restaurant.slug}&t={table.qr_token}
```

On boot the customer app:

1. parses `r` and `t` (`parseQrParams`);
2. resolves them through the `resolve_qr_context` RPC (active restaurant +
   active table, so a token from another restaurant is rejected);
3. keeps the resolved restaurant/table in memory and session storage;
4. removes `r`/`t` from the visible URL with `history.replaceState`.

Missing or partial params, an unknown restaurant, a wrong-restaurant token, and
a deactivated table each render a distinct error screen. Opening `/` with no QR
params uses `VITE_RESTAURANT_SLUG` (plus that restaurant's first active table)
only as a documented development fallback.

## Order placement and guest tracking

- Cart lines are keyed by `menu_item_id` and persisted in `sessionStorage` per
  restaurant + table. A refresh or same-tab Google OAuth redirect keeps the cart.
- The customer menu is loaded live from `menu_categories` / `menu_items`; admin
  edits, price changes, availability, and Storage images appear after reload.
- Admin → Catalog can edit each item's **prep time (minutes)**. Customers do
  not see per-item prep estimates or the order ETA; the value remains stored
  server-side for future operational use.
- Checkout collects a name and optional notes, then mounts a Stripe
  `PaymentElement` (card, Apple Pay and Google Pay where available). Pressing
  Pay creates a **pending** order and PaymentIntent via
  `POST /api/create-payment-intent`; the Stripe webhook then confirms the order
  and stores the receipt. If `VITE_STRIPE_PUBLISHABLE_KEY` is empty, checkout
  shows an honest "Payments are not configured" notice.
- Staff can create an order in person from `/staff` → **New order**. The order
  is priced by `staff_place_order(...)`, inserted as `confirmed`, and appears on
  the kitchen board immediately. A table is optional (counter/takeaway); staff
  can optionally record payment collected at the counter. Without that flag no
  payment row is written, so the app never reports money it did not capture.
- A confirmed order marks its table `occupied` automatically. Staff remain in
  control of freeing or cleaning the table. Additional orders are still allowed
  on an occupied table, and the floor plan shows the latest order's customer
  name.
- Every restaurant has one permanent **Counter / Pick-up** system table. It is
  created with the restaurant, listed first, cannot be edited structurally or
  deleted, and can only be enabled/disabled in Admin → Tables. It has no
  occupied/free/cleaning status and is hidden from the staff floor plan, but
  remains available in staff New order and customer QR ordering. Owners manage
  all other tables normally.
- Customers can view their Stripe receipt and see whether an order was
  **partially refunded** or **fully refunded** in order history and on the
  public tracking page.
- A guest who signs in from the confirmation screen claims that order using its
  opaque tracking token, so it appears in their order history.
- `place_order(...)` is a `SECURITY DEFINER` RPC. It validates the restaurant,
  table and every menu item, recomputes all prices/tax/totals server-side, and
  inserts `orders` + `order_items` atomically. The client only sends menu item
  ids and quantities.
- Pricing is **GST-inclusive**: `total = Σ(price × qty)`,
  `tax = round(total × rate / (1 + rate), 2)`, `subtotal = total − tax`.
- Each order gets an opaque `orders.tracking_token`. The public tracking route
  reads `get_order_tracking(token)` and never exposes arbitrary order rows.
  Guests poll every ~7 seconds (Realtime is RLS-filtered for anon); signed-in
  owners/staff also receive Realtime updates. Polling stops at
  `completed`/`cancelled`.
- Customer order history reads `order_items` and links to the same tracking page.

## Database setup

The default reviewer path uses the **hosted demo Supabase project** already
configured in `.env.local`. No database setup is required for that path.

The repository also contains everything needed to create a separate database
from scratch, either in a new Supabase cloud project or in a fully local
Supabase stack.

### `supabase/schema.sql` — one-file schema

`supabase/schema.sql` is generated from the numbered migrations in
`supabase/migrations/` (including
`20261105025454_add_menu_item_dietary_tags.sql`). It creates the same tables,
enums, functions, RLS policies, triggers, storage buckets, and Realtime
publication as the migrations.

Use it when you want to create the schema by running **one SQL file**:

1. Open the Supabase SQL Editor for an **empty** project.
2. Paste the contents of `supabase/schema.sql`.
3. Run it once.

Important:

- This is a **Supabase** database, not plain PostgreSQL. The file expects the
  `auth` and `storage` schemas, the `anon` / `authenticated` / `service_role`
  roles, and the `supabase_realtime` publication to exist.
- It creates **schema only**. It does not create the demo restaurant, demo
  accounts, or menu/order data.
- The numbered migrations remain the source of truth. Regenerate the bundle
  after changing a migration:
  ```bash
  npm run db:bundle
  ```

### Option 1 — a new Supabase cloud project

1. Create a free project at <https://supabase.com>.
2. Open **SQL Editor** and run `supabase/schema.sql`.
3. Import the demo data (see [Data export and import](#data-export-and-import)),
   or create the owner account and run `supabase/seed.sql` manually.
4. Copy the project URL and publishable key into `.env.local`.
5. Run `npm run dev`.

### Option 2 — a fully local Supabase stack

This is optional and requires Docker. It gives you the database, Auth, Storage,
Realtime, and Studio on your machine.

1. Install **Docker Desktop** (or OrbStack) and the **Supabase CLI**:
   ```bash
   npm install --save-dev supabase
   ```
   The repository already includes `supabase/config.toml`.
2. Start the stack:
   ```bash
   npx supabase start
   ```
   On the first run this applies the migrations and downloads the Docker
   images. `supabase/config.toml` disables the demo seed, because
   `supabase/seed.sql` expects the demo restaurant and accounts to exist
   already.
3. Copy the local API URL and publishable/anon key from:
   ```bash
   npx supabase status
   ```
4. Import the exported data (see below), or create the demo accounts manually
   in local Studio at <http://127.0.0.1:54323>.
5. Put the local values in `.env.local` and restart `npm run dev`.

Useful local commands:

```bash
npx supabase status          # Show URLs, keys, and database URL
npx supabase db reset        # Re-apply migrations (seed stays disabled)
npx supabase stop            # Stop the stack
npx supabase stop --no-backup # Stop and delete local data
```

### Data export and import

The hosted project's data can be exported for inspection or for a local copy.
The repository includes an export helper:

```bash
# Install the PostgreSQL client tools if pg_dump is not available:
#   macOS: brew install libpq
#          export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
#   Windows: install PostgreSQL client tools or use the Supabase CLI with Docker

DATABASE_URL='postgresql://postgres.<ref>:<password>@<host>:5432/postgres' \
  npm run db:export
```

Or use the password-prompt helper, which reads the password silently and never
stores it:

```bash
npm run db:export:prompt
```

Use the connection string from **Supabase Dashboard → Project Settings →
Database**. Use the direct connection string if available, or the session
pooler string on IPv4-only networks. The export produces two files:

| File | Contents | Needed for |
| --- | --- | --- |
| `supabase/auth_data.sql` | `auth.users` + `auth.identities` | Working local logins |
| `supabase/public_data.sql` | All `public` schema data (restaurant, menu, tables, orders, payments, refunds, profiles) | App data |

Both files are git-ignored. The submission ZIP includes them, and the companion
`QuickTabPayments-database.zip` packages them with `01_schema.sql`,
`02_auth_users.sql`, `03_app_data.sql`, and a one-run `quicktab_full.sql`.
Do **not** publish them: `auth_data.sql` contains password hashes.

The SQL dump does not include files stored in Supabase Storage (for example,
images uploaded through the admin UI). Several demo items use the local
`public/menu/*.jpg` assets; others store absolute Supabase Storage URLs that
still resolve while the hosted project is online. For a fully self-contained
restore, export the Storage bucket separately.

Both dumps use `--inserts --on-conflict-do-nothing`, so the import is safe to
re-run. Import order matters: the auth users must exist before the public data
references them. The `handle_new_user()` trigger creates profile rows when the
auth users are inserted; the public dump's profile rows are then skipped
instead of causing duplicate-key errors.

**Import order:**

```bash
# 1. Schema (cloud project or a local database that has no schema yet).
#    For a local Supabase CLI project, skip this: `supabase start` already
#    applied the migrations.
psql "$DATABASE_URL" -f supabase/schema.sql

# 2. Auth accounts first, so profiles/staff/restaurant foreign keys resolve.
psql "$DATABASE_URL" -f supabase/auth_data.sql

# 3. Then the app data.
psql "$DATABASE_URL" -f supabase/public_data.sql
```

For a local Supabase stack, `$DATABASE_URL` is normally:

```text
postgresql://postgres:postgres@127.0.0.1:54322/postgres
```

If `psql` is not installed, install the PostgreSQL client tools (`libpq` on
macOS) or run the files through the Supabase Studio SQL Editor.

**Auth caveat:** the exported auth data is tied to the Supabase Auth version
that produced it. If the local stack is much newer or older, the insert may fail
because of schema differences. If that happens, either:

- create the three demo accounts manually in local Studio and use the demo seed
  instead of the exported data, or
- use a new cloud Supabase project, where the Auth schema is the same as the
  hosted project.

If you create users manually, their UUIDs will not match the exported
`profiles` / `restaurant_staff` / `restaurants.owner_id` rows, so use the
exported data or the demo seed instead of mixing both paths.

### Seed data (`supabase/seed.sql`)

`supabase/seed.sql` contains the demo café menu, tables, sample orders,
payments, and refunds. It is **not** a bootstrap: it looks up the existing
`quicktab-demo-cafe` restaurant and raises an error if the restaurant or demo
accounts are missing.

Use it only after the restaurant and owner account exist, for example in the
hosted project or after the data import. `supabase/config.toml` disables it for
the local stack so that `supabase start` does not fail on an empty database.

### Migrations and checks

The numbered migrations in `supabase/migrations/` are the source of truth:

- `0001` … `0015` create the profiles table, enums, tenants, menus, orders,
  payments, refunds, RLS policies, Storage buckets, staff management,
  restaurant invites, order placement, and guest tracking.
- `0016_phase6_payments.sql` makes `place_order` create `pending` orders and
  adds the service-role payment/refund RPCs.
- `0017_claim_guest_order.sql` lets a guest claim an order after signing in.
- `0018_phase6_rpc_lockdown.sql` revokes the payment RPCs from `anon` and
  `authenticated` (Supabase grants them directly by default) and keeps them
  service-role only.
- `0019_tracking_payment_details.sql` adds payment status, receipt URL, amount
  paid and refunded total to the token-scoped tracking RPC.
- `20261105025454_add_menu_item_dietary_tags.sql` adds dietary tags to menu
  items.
- `20261119010000_staff_place_order.sql` adds the active-staff-only
  `staff_place_order(...)` RPC for counter/table orders, with server-side
  pricing/modifier validation and an optional counter payment record.
- `20261119040000_orders_mark_table_occupied.sql` marks a table occupied when
  an order becomes confirmed, while leaving staff in control of freeing it.
- `20261119050000_pickup_table.sql` adds the permanent non-deletable
  Counter / Pick-up system table, backfills existing restaurants, and creates
  it automatically during onboarding.
- `20261119060000_pickup_table_no_status.sql` keeps the pickup point out of
  table occupancy: confirmed orders never change its status and the guard
  freezes it.
- `20261119080000_add_staff_role.sql` adds the `staff` role used by the staff
  workspace.
- `20261119090000_role_permissions.sql` narrows manager grants: owners and
  managers are owner-managed, while managers may add/manage staff and kitchen
  accounts.
- `20261119100000_refund_guards_inflight.sql` counts in-flight (`requested`)
  refunds in the amount/quantity guards and locks the payment/order-item rows,
  so concurrent refunds cannot both pass the cap.
- `20261119110000_checkout_idempotency.sql` adds `orders.idempotency_key` and
  makes `place_order` return the original order when a checkout retries with
  the same key, so a lost response cannot create a duplicate pending order.
- `20261119120000_order_number_counters.sql` replaces the daily `count(*) + 1`
  numbering in `place_order`/`staff_place_order` with an atomic
  `order_counters` row per restaurant and day. Numbers stay four digits up to
  9999 and grow past it instead of truncating.
- `supabase/schema.sql` is the generated one-file bundle. Do not edit it by
  hand; change the migrations and run `npm run db:bundle`.

`supabase/tests/rls_checks.sql` is a manual verification script: fill in the
`<...>` placeholders from the helper queries at the top of each section, run it
in the SQL Editor, and compare the printed results/comments. It covers guest
placement, tampered prices, cross-restaurant items, deactivated tables, guest
tracking, guest-order claiming, and the service-role-only payment RPC grants.

## Project Structure

The app is organised by feature surface rather than by generic `components/` and
`pages/` folders:

```text
QuickTabPayments/
├── public/                     # Static assets served as-is
├── scripts/
│   ├── build-schema-bundle.mjs # Generates supabase/schema.sql
│   ├── dev-stripe.mjs          # Local Stripe webhook forwarding (no login)
│   ├── export-db.sh            # Exports hosted data for local import
│   ├── export-db-prompt.sh     # Same export with a silent password prompt
│   ├── make-submission.sh      # Builds the Canvas app/database ZIPs
│   └── ping-db.mjs             # Keep-alive/health check for Supabase
├── src/
│   ├── apps/
│   │   ├── customer/           # Customer app (QR menu, cart, checkout, tracking)
│   │   ├── staff/              # Staff dashboard (route: /staff)
│   │   └── admin/              # Admin dashboard (route: /admin)
│   ├── routes/
│   │   └── AppRoutes.tsx       # Router; lazy-loads each app
│   ├── shared/
│   │   ├── auth/               # AuthContext + useAuth hook
│   │   ├── lib/                # Supabase client, generated DB types, helpers
│   │   ├── types/              # Shared TypeScript types
│   │   └── ui/                 # Shared UI + shadcn primitives
│   ├── test/
│   │   └── setup.ts            # Vitest setup (Testing Library, jsdom shims)
│   ├── index.css
│   └── main.tsx                # App entry point
├── supabase/
│   ├── migrations/             # SQL migrations (source of truth)
│   ├── tests/                  # Manual RLS / RPC verification checks
│   ├── config.toml             # Local Supabase CLI configuration
│   ├── schema.sql              # Generated one-file schema bundle
│   ├── seed.sql                # Demo menu/order data (not a bootstrap)
│   ├── auth_data.sql           # Exported auth data (git-ignored)
│   └── public_data.sql         # Exported public data (git-ignored)
├── .env.example
├── .env.local                  # Hosted demo credentials (git-ignored)
├── DATABASE.md                 # Database restore guide
├── DEMO_CREDENTIALS.md         # Demo account passwords (git-ignored)
├── index.html
├── package.json
├── tsconfig.json
├── vite.config.ts
└── README.md
```

Each app folder co-locates its styles and tests (e.g. `App.module.css`,
`App.test.tsx`). The exact structure may grow as additional features are
implemented.

## Development Workflow

1. Create or update a feature in `src/`.
2. Run the development server with `npm run dev`.
3. Check the application in the browser.
4. Run linting and tests before committing changes.
5. Create a Git commit with a descriptive message.
6. If you changed a migration, regenerate the bundle with `npm run db:bundle`.

## Testing

Unit and integration tests use **Vitest** with **React Testing Library**, running
against a jsdom environment. The configuration lives in `vitest.config.ts` and
`src/test/setup.ts`; test files sit next to the code they cover as
`*.test.ts(x)` and are discovered under `src/`.

```bash
npm run test        # Run the suite once
npm run test:watch  # Re-run on change while developing
```

The suite covers the customer QR/menu/cart/checkout/tracking data layer, staff
order creation, admin mappers, and shared helpers. Playwright covers a customer smoke test and a
gated payment lifecycle spec (`npm run test:e2e`).

### End-to-end (Playwright)

The E2E specs target a deterministic fixture instead of the demo data. Apply
`supabase/e2e_seed.sql` to the project (it is idempotent and only touches the
`e2e-bistro` restaurant), then run with:

```bash
E2E_TABLE_TOKEN=e2e-table-token-fixed npm run test:e2e
```

Optional coverage: `STRIPE_TEST=1` (plus the Stripe keys and webhook relay) adds
the paid journey; `E2E_STAFF_EMAIL`/`E2E_STAFF_PASSWORD` add the kitchen-board
advancement (that auth user must exist and is linked to `e2e-bistro` by the
seed). Without the env values the specs skip, so an offline run stays green.
CI (`.github/workflows/e2e.yml`) runs the same suite as a blocking check; see
the seed header for the human steps.

## Build and Deployment

A production build can be created locally with:

```bash
npm run build
```

The generated production files are placed in the `dist/` directory.

The project is intended to be deployed using **Vercel**. When deploying, set
`VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, and
`VITE_STRIPE_PUBLISHABLE_KEY` (build-time) in the project's environment
variables, plus the server-only `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`,
`SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY`. In
Supabase **Authentication → URL Configuration** set the Site URL to the
deployed origin and add both `https://<domain>/**` and
`http://localhost:5173/**` to the Redirect URLs. The `vercel.json` SPA rewrite
keeps `/admin`, `/staff`, and `/order/:number` working on a hard refresh while
letting `/api/*` reach the serverless functions.

### Automated deploys (GitHub Actions)

`.github/workflows/deploy.yml` deploys with the Vercel CLI:

- **Push to `main`** → Production deployment (`vercel build --prod` then
  `vercel deploy --prebuilt --prod`), recorded in the `production` GitHub
  environment.
- **Pull request** → Preview deployment, recorded in the `preview` environment.
  Its URL is posted in a single **sticky PR comment** (`<!-- vercel-preview -->`
  marker) and updated on every new push instead of adding another comment.

Required repository secrets (Settings → Secrets and variables → Actions):

| Secret | Where to get it |
| --- | --- |
| `VERCEL_TOKEN` | Vercel → Account Settings → Tokens |
| `VERCEL_ORG_ID` | `vercel link` / `vercel inspect`, or the Vercel project settings |
| `VERCEL_PROJECT_ID` | `vercel link` / `vercel inspect`, or the Vercel project settings |

Until those secrets exist, preview runs skip with a workflow notice and pushes
to `main` fail loudly. `ci.yml` remains the quality gate; the deploy workflow
only builds what Vercel needs (no duplicated lint/test run).

The `/staff` route is auth-gated: signed-out visitors get a staff sign-in
screen, and signed-in users without an active membership see a no-access state.
Reservations are hidden behind `RESERVATIONS_ENABLED` until they have a backing
table.

## Troubleshooting

### “Supabase is not configured”

`.env.local` is missing or does not contain both values. Copy `.env.example` to
`.env.local` and fill in the URL/key, then restart `npm run dev`.

### The app loads but there is no menu / every request fails

The hosted Supabase project is probably paused or unavailable. The project
owner must unpause it in the Supabase dashboard. Free projects pause after a
period of inactivity.

### Admin sign-in fails

Use the exact email/password pairs in `DEMO_CREDENTIALS.md`. Email confirmation
must already be complete for those accounts. Google sign-in is optional and is
not configured for localhost; use email/password.

### `/staff` says “No active staff restaurant found”

Sign in at `/staff` with a staff account that has an active restaurant
membership. Owners and managers can add team members in Admin → Users. A
signed-in account without a membership sees the no-access screen.

### Node version errors

QuickTab requires Node.js 22.12 or newer. Check `node -v` and install the
current LTS release if needed. The repository includes `.nvmrc` for nvm users:

```bash
nvm use
```

### Local Supabase / Docker errors

- Make sure Docker Desktop or OrbStack is running.
- Start the stack with `npx supabase start`.
- If a port is already in use, stop other local Supabase projects with
  `npx supabase stop --all`, or adjust the ports in `supabase/config.toml`.
- `supabase/config.toml` disables the demo seed. If you use an older generated
  config, set `[db.seed] enabled = false` before `npx supabase start`.

### Import fails with a foreign-key error

Import `supabase/auth_data.sql` **before** `supabase/public_data.sql`. The
public data references auth user IDs through `profiles`, `restaurant_staff`,
and `restaurants.owner_id`. Both dumps use `ON CONFLICT DO NOTHING`, so
re-running them is safe.

### `pg_dump: command not found`

Install the PostgreSQL client tools:

```bash
# macOS
brew install libpq
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
```

Then rerun `npm run db:export` with `DATABASE_URL` set.

### Reset the local database

```bash
npx supabase db reset
```

This re-applies the migrations. The seed is disabled, so import the data files
again afterwards if you need the demo data.

## Project Documentation

The project proposal and research cover the technology choices, system design, testing strategy, deployment approach, security considerations, and business model for QuickTab.

## Repository

GitHub: <https://github.com/phelippe-ait/QuickTabPayments>

## License

This project is currently being developed as part of an academic project at AIT (Academy of Interactive Technology).
