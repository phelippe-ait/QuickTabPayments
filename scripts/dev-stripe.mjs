/**
 * Local Stripe webhook forwarding for the demo.
 *
 * `npm run dev:stripe`
 *
 * Uses the test-mode secret key already in `.env.local`, so no Stripe account
 * or `stripe login` is required. If the global Stripe CLI is not installed,
 * it falls back to `npx -y @stripe/cli`.
 *
 * It also refreshes STRIPE_WEBHOOK_SECRET in `.env.local` from the CLI, because
 * the CLI signing secret is not the same as a Dashboard endpoint secret. Start
 * this before `npm run dev:all` so the API runner loads the current secret.
 */
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { spawn, spawnSync } from "node:child_process";

const ENV_PATH = ".env.local";
const FORWARD_TO = "http://127.0.0.1:3001/api/webhooks/stripe";
const EVENTS = [
  "payment_intent.succeeded",
  "payment_intent.payment_failed",
  "charge.refunded",
].join(",");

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

function hasStripeCli() {
  const probe = spawnSync("stripe", ["--version"], {
    stdio: "ignore",
    shell: process.platform === "win32",
  });
  return !probe.error && probe.status === 0;
}

function syncWebhookSecret(secret) {
  let content = readFileSync(ENV_PATH, "utf8");
  const line = `STRIPE_WEBHOOK_SECRET=${secret}`;
  if (/^STRIPE_WEBHOOK_SECRET=.*$/m.test(content)) {
    content = content.replace(/^STRIPE_WEBHOOK_SECRET=.*$/m, line);
  } else {
    content = `${content.replace(/\s*$/, "")}\n${line}\n`;
  }
  writeFileSync(ENV_PATH, content);
}

const env = loadEnv(ENV_PATH);
const secretKey = (process.env.STRIPE_SECRET_KEY ?? env.STRIPE_SECRET_KEY ?? "").trim();
if (!secretKey) {
  console.error("STRIPE_SECRET_KEY is missing from .env.local.");
  process.exit(1);
}

const useNpx = !hasStripeCli();
const command = useNpx ? "npx" : "stripe";
const prefix = useNpx ? ["-y", "@stripe/cli"] : [];
const spawnOptions = { stdio: "inherit", shell: process.platform === "win32" };
if (useNpx) {
  console.log("Stripe CLI not found; using `npx @stripe/cli` (first run downloads it).");
}

const printed = spawnSync(
  command,
  [...prefix, "listen", "--api-key", secretKey, "--print-secret"],
  { encoding: "utf8", shell: process.platform === "win32" },
);

if (printed.error || printed.status !== 0) {
  console.error("Could not start the Stripe CLI.");
  console.error(printed.error?.message ?? printed.stderr);
  console.error("Install it with `brew install stripe`, or rerun with network access.");
  process.exit(1);
}

const webhookSecret = printed.stdout.trim().split(/\s+/).pop() ?? "";
if (!webhookSecret.startsWith("whsec_")) {
  console.error("Unexpected output from `stripe listen --print-secret`:");
  console.error(printed.stdout);
  process.exit(1);
}

syncWebhookSecret(webhookSecret);
console.log("Updated STRIPE_WEBHOOK_SECRET in .env.local.");
console.log("Start the app in another terminal with `npm run dev:all`.");
console.log("If the app was already running, restart it once so the API loads the new secret.");
console.log(`Forwarding Stripe test events to ${FORWARD_TO}`);
console.log("Keep this terminal open while testing checkout. Press Ctrl+C to stop.");

const child = spawn(
  command,
  [
    ...prefix,
    "listen",
    "--api-key",
    secretKey,
    "--forward-to",
    FORWARD_TO,
    "--events",
    EVENTS,
  ],
  spawnOptions,
);

child.on("exit", (code) => process.exit(code ?? 0));
