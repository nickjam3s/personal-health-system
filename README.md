# Personal Health System

Turn Claude into your own daily health analyst — backed by a database you control.

A lightweight, self-hostable system pairing a **Claude Project** (the analyst —
it holds the skills, your files, and your instructions) with a **Cloudflare D1
database** (the memory). You log each day in plain language;
Claude stores it as one continuously-updated master log, reviews your blood work
and body scans over time, and gives direct, trend-based guidance instead of
point-in-time snapshots. Three skills, your data, your accounts.

## What it does
- **Daily logging** — weight, training, meals, water, sleep, and any
  clinician-prescribed protocol, in a quick morning/evening chat.
- **Longitudinal analysis** — new labs and InBody/DEXA scans compared against your
  history, so you see trends, not isolated numbers.
- **One source of truth** — the master log lives in a single Cloudflare D1 row that
  overwrites in place. No duplicate files; every chat reads the same record.
- **Whole-person onboarding** — a guided interview covering goals, history, stress,
  sleep, and what success actually feels like — not just stats.

## What it is *not*
A tracking-and-analysis tool, **not a doctor.** It does not diagnose, prescribe, or
tell you to start/stop/change any medication or dose. Anything concerning goes to a
licensed provider — the system helps you walk in informed. Any prescription,
hormone, or injectable protocol stays managed by *your* prescriber.

## The three skills
| Skill | When | What |
|---|---|---|
| `health-system-onboard` | First-time setup | Interviews you, then walks you through setting up your Project instructions, your D1 database, and configuring the daily skills. |
| `health-log-open` | Each morning | Reads your log from D1, confirms last logged date, serves today's session, flags doses due. |
| `health-log-close` | Each night | Compiles the day, prepends it (newest on top), writes back to D1 — overwrite in place. |

## Quick start
1. **Create a Claude Project to hold the system.** Name it something like
   "Personal Health — [you]." The Project is the container: your three skills,
   your uploaded files, and your custom instructions all live inside it, so every
   chat you start in the Project has the full picture.
2. **Add the three skills to that Project** (Claude Desktop → open the Project →
   add/enable skills).
3. **Run onboarding** — start a chat inside the Project and say "set up the health
   system." It runs the interview and your Project instructions. For storage, you
   just create a **free Cloudflare account** and connect the **Cloudflare
   connector** in Claude — then Claude builds the D1 database and table for you
   **and writes your own database ID + user id into the two daily skills.** No
   UUID copying or CLI required.
4. **Upload your files to the Project:** blood work, InBody/DEXA, other metrics.
5. Log day one; run close. Tomorrow's open skill reporting today's date = working.

See [`health-system-onboard/references/cloudflare-setup.md`](health-system-onboard/references/cloudflare-setup.md)
for database setup (dashboard, connector, and CLI paths).

## Requirements
- A Claude account with Projects and skills support (Claude Desktop or web).
- A free Cloudflare account (for D1).
- Your own health data: labs and a body-composition scan (InBody/DEXA preferred;
  consumer bioimpedance scales are reliable for weight only).

## Sharing & responsibility
Built for personal use. Adapting it to serve other people — beyond yourself and
friends running their own copies — means holding others' health data, which carries
real privacy and compliance obligations (HIPAA and more) this repo does not address.
Design for that from line one.

## License
MIT — no warranty. Not medical software; makes no clinical claims.

---
*Built with Claude. Your data, your accounts, your control.*
