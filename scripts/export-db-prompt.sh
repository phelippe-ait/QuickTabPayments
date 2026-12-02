#!/usr/bin/env bash
#
# Export the hosted demo database with a silent password prompt.
#
# Usage:
#   npm run db:export:prompt
#
# The password is read with `read -s`, exported as PGPASSWORD for pg_dump, and
# never written to disk or printed. You can also supply your own connection
# string (including the password) via DATABASE_URL and run `npm run db:export`.
set -euo pipefail
cd "$(dirname "$0")/.."

# Homebrew's libpq is installed on this machine but is not always on PATH.
if ! command -v pg_dump >/dev/null 2>&1 && [[ -x /opt/homebrew/opt/libpq/bin/pg_dump ]]; then
  export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
fi

if ! command -v pg_dump >/dev/null 2>&1; then
  echo "pg_dump was not found. Install the PostgreSQL client tools first:" >&2
  echo "  brew install libpq" >&2
  echo "  export PATH=\"/opt/homebrew/opt/libpq/bin:\$PATH\"" >&2
  exit 1
fi

if [[ -z "${DATABASE_URL:-}" ]]; then
  REF="$(cat supabase/.temp/project-ref 2>/dev/null || echo ukvscwzufinblsyupdqg)"
  HOST="$(sed -E 's#^postgresql://[^@]+@([^:/]+).*#\1#' supabase/.temp/pooler-url 2>/dev/null || true)"
  HOST="${HOST:-aws-0-ap-northeast-1.pooler.supabase.com}"

  printf "Supabase database password for %s: " "$REF" >&2
  read -r -s DB_PASSWORD
  echo >&2
  if [[ -z "$DB_PASSWORD" ]]; then
    echo "No password entered." >&2
    exit 1
  fi

  export PGPASSWORD="$DB_PASSWORD"
  export DATABASE_URL="postgresql://postgres.${REF}@${HOST}:5432/postgres?sslmode=require"
fi

echo "Exporting auth users and public data..." >&2
npm run db:export
