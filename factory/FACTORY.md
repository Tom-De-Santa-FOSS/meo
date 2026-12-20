# The factory

Six agent seats build one stage at a time from a single kickoff message. One seat plans, three write, two judge. Nothing is marked done by the seat that wrote it: only the checker sets a pass flag.

## Seats

| Seat | Owns | Never does |
|---|---|---|
| **planner** | The requirement ledger, the order of work, who owns which file, rulings on unclear spec text, the call that a stage is final | Writes product code; marks anything as passed |
| **builder** | The first working version of the service: source, build file, run instructions, unit tests | Marks its own work as passed; edits a check to make it pass |
| **checker** | An acceptance suite written from the spec before any code exists; the supplied checks; the pass flags; the final clean-checkout gate | Fixes the product: it returns a failing check and the author fixes it |
| **tuner** | Every outcome scored with a number, by experiment against the supplied scorer; diff review of each builder commit; an audit of the ledger against the spec | Tunes after the final check; measures with anything but the supplied scorer |
| **designer** | Every page a person sees, from the builder's first working version on | Changes text or elements the spec fixes |
| **critic** | Uses the running pages in a browser at phone and desktop width and posts ranked findings | Opens the code; commits |

Each mandate starts with the harness, model and effort its seat runs. `seats.sh` and `run.sh` read those lines, so changing a seat's model is a one-line edit. The mandates name no task, language or product: the kickoff carries all of that.

## How a stage runs

1. **Ledger first.** The planner turns every sentence of required behaviour in the spec into a numbered ledger item with how it will be verified. Limits on speed, volume and durability are items too.
2. **Interface before code.** The planner writes down which seat owns which file and the interface between them.
3. **Parallel start.** The planner hands the full spec to builder, checker, tuner and designer at once. The checker writes its tests from the spec alone, so they exist before the code does.
4. **Thin path, then slices.** The builder commits a version that builds and starts from a clean checkout, then widens it. From that first version the tuner owns the scored files and the designer owns the pages.
5. **Review in the room.** The tuner reviews each builder commit by diff. The critic reviews each designer commit in a browser; high findings go back to the designer, at most two rounds.
6. **Reject, fix, recheck.** A rejection names the ledger item, quotes the spec and includes a check that fails now. The author fixes it; the checker reruns.
7. **Final gate.** When builder, tuner and designer have each posted "no change pending", the checker runs the supplied checks in graded mode on a fresh clone and sends its verdict to the planner.
8. **Final.** The planner commits `Stage N final` only after every ledger item is passed. Any commit after a pass re-opens the stage.

Every handoff is a room message that carries the whole task, spec text included, and names who acts next. The seats' memory is three files in the result repository: the ledger, the decisions file and the lessons file.

## Closing items

Copied into every stage's ledger; the checker flags each with evidence:

1. Baseline and candidate scored by the supplied scorer on the same inputs, and one input replayed by the checker.
2. A search of committed files for machine paths, account names and handles returns nothing.
3. A fresh clone builds and starts from its run instructions alone, without network; the slowest response is posted against the limit.
4. Every commit carries its author seat's name, and earlier stage folders are unchanged.
5. Every page was viewed at phone and desktop width in each state the spec names, with the critic's last review posted.
6. Every search in scored code has a time budget and falls back to the baseline answer, with a test that shows it.

## Design choices and why

| Choice | Reason |
|---|---|
| The checker writes tests from the spec before seeing code | Only a sample of the judges' tests ship. Tests written from the spec cover what the sample never asks. |
| Only the checker sets a pass flag | A seat that grades its own work passes it. |
| A separate seat for scored logic | Tuning a score and building a service pull in different directions. The tuner commits a first version early and stops after two experiments that gain nothing. |
| A critic that never reads code | It judges the pages as their user would, so a page that works but reads badly still gets sent back. |
| One room, one kickoff per stage | Later-stage material stays unopened until the stage before it is final. No person speaks after the kickoff. |
| An empty Claude Code profile for the seats | Anything in a personal profile reaches every seat as hidden instructions. The seats may load only the skills shipped in `mandates/skills/`. |
| Short mandates | Seats skipped sub-points in long sheets. Only rules that fixed a real fault were kept. |

## Rules that came from real faults

| Fault seen in practice runs | Rule now in the mandates |
|---|---|
| Responses too slow at the largest data size | The checker fails anything slower than half the stated limit at the largest volume |
| Writes lost under simultaneous load after a forced restart | The checker's restart test: concurrent writers, a kill, a replay |
| Machine paths committed into files | Closing item 2 |
| Commits signed by the wrong seat | Seats give their identity on each commit command; closing item 4 |
| The scored-logic seat tuned while the others waited | Commit a first version first; stop after two experiments that gain nothing |
| A stopped seat never resumed | Every handoff names who acts next; seats wait for long commands inside the same turn |

## Limits we know about

- The acceptance suite is written by a seat reading the same spec as the builder. A shared misreading passes both. The decisions file records each contested reading so a reviewer can find them.
- The factory ran on Claude Code. Any model Band can run may fill a seat, open-weights models included, but other models and harnesses are untested here.
- A stage needs an uninterrupted usage window. A seat stopped by a usage limit or a shutdown does not come back by itself.
