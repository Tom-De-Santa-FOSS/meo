---
name: pstack-hillclimb
description: "Load when your job is to improve one measured score by many small experiments. One change, one measurement, keep or revert, with a committed results table."
---

# Hillclimb

Adapted from pstack by Lauren Tan (MIT, see ../PSTACK-LICENSE).

Improve one number by experiment. One change, one measurement, keep or revert. Never stack untested changes. Never claim a win from reading code. The data decides.

**Your own mandate decides when to stop. It overrides anything here.**

## Setup

1. **Fix the metric and the direction.** Say which way is better. Do not change either later.
2. **Freeze the ruler.** The measuring command is the job's supplied generator and scorer. Do not edit it. Changing it voids every earlier number.
3. **Measure with many generated runs,** not one. Use the median or the mean of many.
4. **Baseline first.** Measure the unchanged code. Run the product's own tests and the build and make sure all are green. This is the regression gate. Checks your mandate gives to another seat stay theirs.
5. **Create the results table** in the repository and commit it. Do not gitignore it. One row per attempt: id, hypothesis, change, before, after, verdict (kept or reverted). Read it before each attempt so you do not repeat yourself.

## Loop

For each attempt:
1. **Write a hypothesis that names a mechanism.** "Cache the parsed config because it is re-read on every call" is good. "Try caching something" is not.
2. **Make one change.**
3. **Measure candidate and baseline on the same inputs,** with the frozen command.
4. **Run the regression gate.** The product's own tests and the build must stay green.
5. **Keep or revert.** Keep only if the score moves past the noise and the gate is green. Otherwise revert the whole change. A tweak that "might help" does not ride along.
6. **One commit per kept change.** Stage only the files you changed. The commit includes the new table row.
7. **Log a row** for every attempt, kept or reverted. Commit reverted rows with the table.

## Rules of thumb

- Correctness and simplicity beat the number. Revert a win that breaks behaviour. Keep a simplification that holds the score.
- After several rejects in a row, change category, combine near-misses, or re-read the code.
- The new baseline is the last kept state.

## Report

The metric and direction, baseline to final, attempts kept and reverted, and the table path.
