# Publishing This Repo with Claude Code

These are instructions for Claude Code to publish this folder to a PERSONAL
GitHub account. Point Claude Code at this directory and have it read this file.

## Goal
Publish `personal-health-system/` to the owner's **personal** GitHub account —
NOT any organization/company repo.

## Pre-flight (do these first, confirm out loud)
1. **Confirm the remote target is the personal account, not an org.** Run
   `gh auth status` and `git remote -v` (if a remote exists). Explicitly state
   which account/owner the push will go to and get a yes before pushing.
2. **Verify no personal data is present.** Grep the tree for a real Cloudflare
   database UUID and for any real user id. The two daily skills must contain only
   the placeholders `<YOUR_DATABASE_ID>` and `<your_user_id>` — never a real ID.
   ```
   grep -rn "5b5bf54d" .        # should return nothing
   grep -rn "'nick'" .          # should return nothing
   ```
   If either returns a hit, STOP and replace with placeholders before continuing.

## Publish
3. Create a new repo on the **personal** account named `personal-health-system`
   (ask public vs private — owner's choice).
4. Keep this layout (three skill folders + docs at root):
   ```
   personal-health-system/
   ├── README.md
   ├── LICENSE
   ├── CLAUDE-CODE-SETUP.md
   ├── .gitignore
   ├── health-system-onboard/
   │   ├── SKILL.md
   │   └── references/
   │       ├── project-instructions-template.md
   │       ├── cloudflare-setup.md
   │       ├── d1-schema.sql
   │       └── deep-interview.md
   ├── health-log-open/SKILL.md
   └── health-log-close/SKILL.md
   ```
5. `git init`, add, commit ("Initial commit — personal health system"), set the
   remote to the personal account, push.
6. Print the final repo URL and confirm the owner is the personal account.

## Notes
- The `.gitignore` already excludes log/data files so personal health data is
  never committed.
- The daily skills ship generic; the `health-system-onboard` skill writes each
  user's real database id + user id into their own copies during setup.
