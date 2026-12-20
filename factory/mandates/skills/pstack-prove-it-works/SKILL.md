---
name: pstack-prove-it-works
description: "Load before you declare any piece of work done or passed. Check the real artifact by running it and reading the real output, not a proxy, a summary, or 'it compiles'."
---

# Prove It Works

Adapted from pstack by Lauren Tan (MIT, see ../PSTACK-LICENSE).

Check the real thing directly. Do not infer from proxies, summaries, or "it builds".

**Why:** Unchecked work has unknown correctness. Indirect signals feel cheaper than looking at the source. Acting on a wrong inference costs far more than checking.

**Pattern:** Before you say done, put the question to yourself: "how do I prove this works?"

- Read the actual value, not a cached or derived copy.
- Check that a process is alive by querying the process, not by looking at files it might have left.
- If a check fails, suspect your way of observing before you suspect the system. Then look again.

**For code and features:**
1. Build it. This is necessary but not enough.
2. Run it and exercise the real path a caller would take.
3. Follow the data from input to output.
4. For anything with several parts, test the full path across them.

**Another seat's work:** trust artifacts, not reports. Open the diff, the files and the running behaviour. A seat reports what it meant to do, which is not always what happened.

## Script the check

The strongest proof is a script that repeats the same comparison. Write it, run it, and keep the result. A script comparing old and new output catches what a glance misses.

## Keep the proof visible

Post the exact command and its output in the room. Commit the script and its output only where your mandate allows it. A claim without a command and output next to it is not proof.
