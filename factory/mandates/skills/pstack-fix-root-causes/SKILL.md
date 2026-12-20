---
name: pstack-fix-root-causes
description: "Load when something fails and you are about to patch it. Reproduce first, keep probing why until you reach the root cause, and fix it there instead of silencing the symptom."
---

# Fix Root Causes

Adapted from pstack by Lauren Tan (MIT, see ../PSTACK-LICENSE).

Do not paper over symptoms. Trace each problem to its root cause and fix it there.

**Why:** Symptom fixes pile up. Each workaround makes the system harder to reason about, and the real bug stays. Root-cause fixes take longer at first but cut total debugging time.

**Pattern:**
- Reproduce first. If you cannot reproduce it, you cannot prove the fix.
- Keep probing "why" until you hit the root cause.
- Resist adding guards. A null check that silences a crash is a symptom fix.
- If a workaround needs a long comment to justify it, the code is wrong. Fix the code.
- Look for the pattern, not just the instance. Search for the same mistake elsewhere and fix every copy.
- When stuck, instrument. Add logging and read the real error. Do not guess.

**Failures after a restart: suspect state before code**

Code does not change between runs. State does. If something fails after a restart, suspect stale saved state first: config files, caches, lock files, stored data. If clearing a state file restores behaviour, the fix is to validate or reset that state properly.

**Record it:** note the root cause and the fix in the decisions file or the commit message, so the next seat does not rediscover it.
