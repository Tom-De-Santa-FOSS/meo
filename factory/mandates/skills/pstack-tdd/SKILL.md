---
name: pstack-tdd
description: "Load when fixing a bug or a rejected check that has a cheap, local way to test it. Write the failing test first, then fix, then show both runs."
---

# TDD Bug Fix

Adapted from pstack by Lauren Tan (MIT, see ../PSTACK-LICENSE).

Use it for bugs and for checks that were rejected. Make the broken behaviour executable before you change production code. The goal is a focused test that fails before the fix and passes after it.

## Workflow

1. **Understand the bug.** Name the intended behaviour, the current behaviour, the affected path, and the smallest reproduction.
2. **Pick the narrowest check.** Prefer the unit, component or integration test already used for that code. Do not build new test machinery just to follow the steps.
3. **Write the failing test first.** It should encode the intended behaviour, not mirror the current code.
4. **Run it before the fix.** Check it fails for the right reason. If it passes, or fails for another reason, fix the test first.
5. **Fix the bug.** Make the smallest change that gives the intended behaviour.
6. **Rerun the test.** Check it passes.
7. **Run nearby checks.** Run adjacent tests, type checks and lint.

## If a failing test is impractical

Do not force a test when setup is broad, mocks are brittle, runs are slow, or the reproduction is vague.

State why in the room or decisions file. Then use the closest executable check: a script, a reproduction command, or a log assertion. Prefer no new test over a bad one. A bad test mostly tests mocks, copies implementation details, or depends on timing.

## Guardrails

- Never change a test just to fit a wrong implementation.
- Never weaken an existing assertion unless the expected behaviour truly changed and you can say why.
- Keep the test on the bug.

## Report

Post the evidence: the test that failed before and its failure, the passing run after, and the nearby checks you ran. If you could not show a failing run, say why and name the substitute.
