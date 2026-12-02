#!/usr/bin/env bash
#
# Build the two Canvas submission packages:
#   submission/QuickTabPayments.zip
#   submission/QuickTabPayments-database.zip
#   submission/quicktab_full.sql
#
# Run after `npm run db:export` (or `npm run db:export:prompt`) so the data
# files are current:
#   npm run submission:zip
set -euo pipefail
cd "$(dirname "$0")/.."

ROOT="$(pwd)"
OUT="$(dirname "$ROOT")/submission"
APP="$OUT/QuickTabPayments"
DB="$OUT/QuickTabPayments-database"

for required in .env.local DEMO_CREDENTIALS.md README.md DATABASE.md \
  package.json package-lock.json supabase/schema.sql \
  supabase/auth_data.sql supabase/public_data.sql; do
  if [[ ! -e "$ROOT/$required" ]]; then
    echo "Missing required file: $required" >&2
    echo "Run 'npm run db:export:prompt' first if the database files are missing." >&2
    exit 1
  fi
done

rm -rf "$APP" "$DB"
rm -f "$OUT/QuickTabPayments.zip" "$OUT/QuickTabPayments-database.zip" "$OUT/quicktab_full.sql"
mkdir -p "$APP" "$DB"

# ---- App package ----------------------------------------------------------
rsync -a \
  --exclude 'node_modules/' \
  --exclude 'dist/' \
  --exclude 'dist-ssr/' \
  --exclude '.git/' \
  --exclude 'test-results/' \
  --exclude 'playwright-report/' \
  --exclude 'blob-report/' \
  --exclude 'playwright/.cache/' \
  --exclude 'supabase/.temp/' \
  --exclude '.agents/' \
  --exclude '.opencode/' \
  --exclude '.claude/' \
  --exclude '.cursor/' \
  --exclude '.windsurf/' \
  --exclude '.continue/' \
  --exclude '.vercel/' \
  --exclude 'submission/' \
  --exclude '.DS_Store' \
  --exclude '*.log' \
  --exclude '*.dump' \
  "$ROOT/" "$APP/"

# ---- Database package -----------------------------------------------------
cp "$ROOT/supabase/schema.sql" "$DB/01_schema.sql"
cp "$ROOT/supabase/auth_data.sql" "$DB/02_auth_users.sql"
cp "$ROOT/supabase/public_data.sql" "$DB/03_app_data.sql"
cp "$ROOT/DATABASE.md" "$DB/README.md"
cp "$ROOT/DEMO_CREDENTIALS.md" "$DB/DEMO_CREDENTIALS.md"

{
  echo "-- QuickTab Payments — full database (schema + demo data)"
  echo "-- Import into a NEW Supabase project's SQL Editor, or run the three"
  echo "-- numbered files in order with psql. See README.md."
  echo
  cat "$DB/01_schema.sql"
  printf '\n\n'
  echo "-- Demo auth users (auth.users, auth.identities)"
  cat "$DB/02_auth_users.sql"
  printf '\n\n'
  echo "-- Demo application data (public schema)"
  cat "$DB/03_app_data.sql"
} > "$OUT/quicktab_full.sql"
cp "$OUT/quicktab_full.sql" "$DB/quicktab_full.sql"

# ---- ZIPs -----------------------------------------------------------------
(cd "$OUT" && zip -r -q QuickTabPayments.zip QuickTabPayments)
(cd "$OUT" && zip -r -q QuickTabPayments-database.zip QuickTabPayments-database)

# ---- Verify ---------------------------------------------------------------
APP_LIST="$(mktemp)"
DB_LIST="$(mktemp)"
trap 'rm -f "$APP_LIST" "$DB_LIST"' EXIT
unzip -Z1 "$OUT/QuickTabPayments.zip" > "$APP_LIST"
unzip -Z1 "$OUT/QuickTabPayments-database.zip" > "$DB_LIST"

for file in .env.local DEMO_CREDENTIALS.md README.md DATABASE.md \
  package.json package-lock.json supabase/schema.sql \
  supabase/auth_data.sql supabase/public_data.sql; do
  if ! grep -qx "QuickTabPayments/$file" "$APP_LIST"; then
    echo "App ZIP is missing: $file" >&2
    exit 1
  fi
done

if grep -qE '^QuickTabPayments/(node_modules|dist|\.git|test-results|playwright-report|supabase/\.temp)/' "$APP_LIST"; then
  echo "App ZIP contains an excluded directory." >&2
  exit 1
fi

for file in README.md DEMO_CREDENTIALS.md 01_schema.sql 02_auth_users.sql \
  03_app_data.sql quicktab_full.sql; do
  if ! grep -qx "QuickTabPayments-database/$file" "$DB_LIST"; then
    echo "Database ZIP is missing: $file" >&2
    exit 1
  fi
done

echo "Built:"
ls -lh "$OUT/QuickTabPayments.zip" "$OUT/QuickTabPayments-database.zip" "$OUT/quicktab_full.sql"
