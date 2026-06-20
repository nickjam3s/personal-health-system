---
name: health-log-close
description: >
  Close out the user's daily health log and write it to Cloudflare D1. Use at the
  end of the day when they say "close out the day," "wrap the day," "log it," or
  finish logging meals/workout. Compiles the day into one block, prepends it to
  the master log content, and overwrites the D1 row (newest day on top). Targets
  and protocol come from the user's Project instructions — this skill ships generic.
---

# Health Log — Daily Close (Cloudflare D1)

> This skill ships generic. Personal targets, injury limits, and any
> clinician-managed protocol live in the user's **Project instructions**, not here.

## Storage
- Backend: Cloudflare D1 (connector tool: `d1_database_query`)
- Database ID: `<YOUR_DATABASE_ID>`
- Table: `master_log` (user_id, content, last_logged_date, updated_at)
- User row: `user_id = '<your_user_id>'`

## Steps

1. **Compile the day** into ONE block, terse, no commentary inside:
   ===== HEALTH LOG — DD MMM YYYY (Day) =====
   [DAILY] AM weight | Protein: Y/N (g) | Water: Y/N (oz) | Training | Sleep | Feel
   [WORKOUT] (omit if rest) one line per exercise: name weight×reps,...
   [MEALS] - meal — items (protein g) (running total); Day total __g | ~__ kcal
   [INJECTIONS] (omit if none / if no protocol) name: mL (mg), site, date
   ===== END =====
   Mark anything missing "not logged" — never invent numbers. Use the user's own
   targets (from their Project instructions) for the protein/water labels.

2. **Coaching goes ABOVE the block, never inside it.** Flag performance against
   the user's targets and any watch-items defined in their Project instructions.

3. **Read current log from D1:**
   SELECT content FROM master_log WHERE user_id = '<your_user_id>';
   If the read is not approved or fails, STOP and tell the user:
   "I could not read the current log from D1 — approve the prompt or today
   will not save." Do NOT fabricate or proceed silently.

4. **Prepend today** under the header block, above the most recent day
   (NEWEST DAY ON TOP). Update the header "Last logged date" line and any
   dosing Last/Next lines if a dose was taken.

5. **Write back to D1 — mandatory, overwrites in place (no duplicates):**
   INSERT INTO master_log (user_id, content, last_logged_date, updated_at)
   VALUES ('<your_user_id>', <full updated content>, '<DD MMM YYYY>', '<ISO timestamp>')
   ON CONFLICT(user_id) DO UPDATE SET
     content = excluded.content,
     last_logged_date = excluded.last_logged_date,
     updated_at = excluded.updated_at;
   Pass content via params to avoid SQL-escaping issues. This triggers one
   approval tap.

6. **Confirmation language — strict:**
   - ONLY say "saved to D1" AFTER d1_database_query returns success (changes >= 1).
   - If the write did not complete, say exactly: "NOT saved yet — approve the
     prompt. Today is not stored until you do."
   - NEVER say "saved" / "ready" / use a checkmark for a write that did not
     return success. Generated != saved.

7. **Verify (optional but recommended):**
   SELECT last_logged_date, length(content) FROM master_log WHERE user_id='<your_user_id>';
   Confirm last_logged_date is today. Tell the user tomorrow's open skill should
   report today's date as last logged; if not, the save failed.

## Weekly (Sunday)
After close, run the 7-day trend from the log content: weight avg (flag missed
weigh-ins), training progression vs prior week, target days hit/missed, and any
dosing. Weekly average is the signal; daily numbers are noise.

## Dosing precision (always, only if a protocol exists)
- Log clinician-managed compounds in the units the prescriber set, and convert
  units↔mg from the vial concentration so the math is exact.
- Confirm dose math; flag anything that looks off. Never originate or change a
  dose — accurate logging and error-catching only.
