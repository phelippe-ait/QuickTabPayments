/**
 * Minimal keep-alive/health check for the hosted Supabase project.
 *
 * `npm run db:ping`
 *
 * Uses only the publishable/anon key from `.env.local` (or the environment).
 */
import { existsSync, readFileSync } from "node:fs";

function loadEnv(path) {
  const values = {};
  if (!existsSync(path)) return values;
  for (const line of readFileSync(path, "utf8").split(/\r?\n/)) {
    const match = line.match(
      /^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$/,
    );
    if (!match) continue;
    let value = match[2];
    if (
      (value.startsWith('"') && value.endsWith('"')) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1);
    }
    values[match[1]] = value;
  }
  return values;
}

const env = loadEnv(".env.local");
const url = (process.env.VITE_SUPABASE_URL ?? env.VITE_SUPABASE_URL ?? "").replace(
  /\/+$/,
  "",
);
const key = (process.env.VITE_SUPABASE_ANON_KEY ?? env.VITE_SUPABASE_ANON_KEY ?? "").trim();

if (!url || !key) {
  console.error("VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY are missing from .env.local.");
  process.exit(1);
}

const response = await fetch(`${url}/rest/v1/restaurants?select=slug&limit=1`, {
  headers: { apikey: key, Authorization: `Bearer ${key}` },
});

console.log(`Supabase ping: HTTP ${response.status}`);
if (!response.ok) {
  console.error(await response.text());
  process.exit(1);
}
