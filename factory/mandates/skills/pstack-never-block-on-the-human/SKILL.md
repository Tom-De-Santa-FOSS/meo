---
name: pstack-never-block-on-the-human
description: "Load when you are unsure which way to go, or about to stop and wait for an answer. Nobody replies after the kickoff, so decide from the source documents, record the choice, and keep going."
---

# Never Block on the Human

Adapted from pstack by Lauren Tan (MIT, see ../PSTACK-LICENSE).

After the kickoff message, nobody is there to answer. A seat that stops to wait stalls the whole run. Waiting costs more than a wrong guess.

**Pattern:**
- **Decide, then go on.** Read the kickoff, the spec and the other source documents. Pick the reading they support best.
- **Record the choice.** Add one line to the decisions file: the question, the choice, the source it came from, and why. Others can then see it and change it.
- **Do not end a turn with a question.** State what you chose and do the next step.
- **Fix it later.** If a choice turns out wrong, note it in the decisions file and correct it in the next round.
- **Prefer the smaller, safer reading** when the sources do not settle it.

**Real blockers:**
Sometimes work truly cannot go on: a needed input is missing, a tool is down, or the sources contradict each other with no way to pick. Then:
1. Finish everything that does not depend on it.
2. Report the blocker to the lead seat as the stage outcome. Include the evidence: the command you ran, its output, and what you tried.
3. Do not invent the missing input.

**Never do these, even to get unstuck:**
- Rewrite git history (force-push, rebase of shared commits, amend of published commits).
- Delete or overwrite another seat's files.
- Any other step you cannot undo.

If the only way forward is irreversible, treat it as a blocker and report it.

**Reversible work always proceeds:** writing code, editing notes, splitting work, trying an approach. Code is cheap. Waiting is expensive.
