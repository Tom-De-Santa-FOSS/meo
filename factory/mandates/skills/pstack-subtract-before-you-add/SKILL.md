---
name: pstack-subtract-before-you-add
description: "Load before you add a feature, refactor, or rewrite. Remove dead weight, redundant guards and empty stubs first, then build on the simpler base."
---

# Subtract Before You Add

Adapted from pstack by Lauren Tan (MIT, see ../PSTACK-LICENSE).

Remove complexity first, then build. Deleting gives a simpler base, so the next addition is smaller and less brittle.

**Why:** Adding to a complex system piles on more complexity. Removing first shrinks the surface, shows the real structure, and often makes the next design obvious. Default to subtraction.

Leave the code slightly simpler than you found it, with the same or a smaller surface.

**Pattern:**
- Put removal before construction.
- Cut before you polish. Reach the minimum first.
- Build for what the spec and the checks need, not for imagined edge cases.
- Add no validator, parser or guard beyond what the spec demands.
- Extra features drag guards behind them. Saving state, retrying, and migrating data each need code to defend their inputs. Skip them unless required.
- Shorten instructions and templates. Drop repeats.
- If a file or reference has nothing new in it, delete it. Do not leave a stub.

**Limits:**
- Only delete what you or your own seat made, or what the spec says to drop. Never delete another seat's files.
- Run the existing checks after each removal. Keep them green.
