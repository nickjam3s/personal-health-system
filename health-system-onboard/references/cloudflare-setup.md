# Cloudflare D1 Setup — Step by Step

D1 is Cloudflare's serverless SQL database. It's free for personal use at this
scale. Your whole health log lives in **one row** that gets overwritten in place
each day — so there's never a pile of duplicate files, and every chat reads the
exact same record.

**The intended path is the connector (Path A): you do two clicks, then Claude
builds the database for you.** The dashboard and CLI paths are fallbacks.

---

## Path A — Cloudflare connector (recommended; Claude does the setup)

This is the design default. You set up an account and connect it; Claude creates
the database and table and reads back the database ID.

**What you do:**
1. **Make a free Cloudflare account** at cloudflare.com and verify your email.
2. **Connect the Cloudflare connector in Claude:** Settings → Connectors →
   add **Cloudflare** → authorize with your Cloudflare account.

**What Claude does (just ask it during onboarding):**
3. Creates a **D1 database** named `health-log-[yourname]`.
4. Runs the `d1-schema.sql` `CREATE TABLE` statement to make the `master_log`
   table.
5. Reads back your **database ID** and writes it into your two daily skills for
   you — no copying a UUID by hand.

Approve the prompts as they appear. (Heads up: every read/write through the
connector asks for a one-tap approval. That's a connector safety feature, the
same for everyone — not a bug. Only a self-deployed Worker removes it.)

---

## Path B — Dashboard (point-and-click fallback)

If the connector isn't available to you:

1. Make a Cloudflare account at cloudflare.com (free). Verify your email.
2. In the dashboard left sidebar, find **Storage & Databases → D1 SQL Database**
   (wording may vary slightly).
3. Click **Create database**. Name it `health-log-[yourname]`. Create it.
4. Open the new database. Find the **Console** / **Query** tab.
5. Paste the contents of `d1-schema.sql` (the `CREATE TABLE` statement) and run it.
   You should see the `master_log` table appear.
6. **Copy your Database ID** — it's shown on the database's page (a long UUID like
   `<YOUR_DATABASE_ID>`). Paste it back to Claude so it can fill in your skills.

---

## Path C — Wrangler CLI (developers only)

```bash
npm install -g wrangler
wrangler login
wrangler d1 create health-log-yourname
# copy the database_id it prints
wrangler d1 execute health-log-yourname --file=./d1-schema.sql
```

---

## After setup

- You have: a D1 database + a `master_log` table + your **database ID**.
- Your **database ID** and a simple **user_id** are written into BOTH the
  `health-log-open` and `health-log-close` skills (Claude does this on Path A).
- Then run your first daily log.

## Honest limitations
- **Approval tap per save** stays unless you deploy your own Cloudflare Worker
  with its own auth (a bigger, optional build). For one person it's a non-issue.
- This is your data in your own Cloudflare account — you control it. If this ever
  grows into something serving other people, that's a different project with real
  privacy/compliance requirements (see whoever shared this with you).
