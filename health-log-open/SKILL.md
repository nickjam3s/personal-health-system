---
name: health-log-open
description: >
  Start the user's daily health log. Use at the beginning of each day when they
  open a new "DD MMM Health Log" chat, or say "start my health log," "open
  today's log," or similar. Pulls the current date, tells them what to title the
  chat, reads their master log from Cloudflare D1, confirms the last logged date,
  then serves today's planned session (with last-time weights) and flags any dose
  due. Protocol, targets, and limits come from the user's Project instructions —
  this skill ships generic.
---

# Health Log — Daily Open (Cloudflare D1)

> This skill ships generic. Your specifics — training split, nutrition targets,
> injury limits, and any clinician-managed protocol — live in your **Project
> instructions** (see `project-instructions-template.md`). This skill reads those
> at runtime; do not hard-code personal medical details here.

## Storage
- Backend: Cloudflare D1 (connector tool: `d1_database_query`)
- Database ID: `<YOUR_DATABASE_ID>`
- Table: `master_log` (columns: user_id, content, last_logged_date, updated_at)
- User row: `user_id = '<your_user_id>'`

## Steps

1. **Get the date.** Call the user-time tool. Greet: "[DD MMM] Health Log —
   let's go." Tell the user to title the chat "[DD MMM] Health Log" if it isn't.

2. **Read the master log from D1.** Run:
   SELECT content, last_logged_date FROM master_log WHERE user_id = '<your_user_id>';
   via `d1_database_query` (database_id above). The `content` field is the
   full markdown log. This triggers one approval tap.
   - If no row returns, tell the user the log is empty and offer to initialize it.

3. **Confirm continuity.** State the `last_logged_date` out loud. If it is not
   yesterday, flag the gap — a day's save was likely missed (the close skill
   write may not have been approved).

4. **Serve today's session.** From the log content and the user's Project
   instructions, find where they are in their training rotation. Present each
   exercise:
   **[Exercise]** — [movement] (muscles) · [1-line cue]
   Sets × Reps · Last time: [weight × reps]
   Pull "last time" from the most recent matching entry; if none, say
   "first time — establish baseline." Honor any injury limits from the Project
   instructions.

5. **Flag dosing due today** (only if the user has a clinician-managed protocol
   in their Project instructions). For each due item, state name, dose in the
   units their prescriber set, and any logging detail (e.g., injection site
   rotation). Convert units↔mg from the vial concentration for accurate logging.
   Never originate or change a dose — this is logging and math-checking only.

6. **Remind AM essentials** as defined in the user's targets (e.g., fasted
   weigh-in, front-loading water).

## Standing rules to honor all day
Pull these from the user's Project instructions — nutrition targets, injury
limits, and any clinically flagged watch-items. Do not invent them and do not
store personal medical details in this file.

## Notes
- This skill only READS D1. Writing happens in health-log-close.
- D1 overwrites in place (single row per user) — no duplicate files. The
  database_id is the permanent reference; the row is always user_id='<your_user_id>'.
