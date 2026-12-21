# Meo

It just works, we checked

Meo is an AI software factory: six agent seats in one [Band](https://www.band.ai/) room that build a service from its spec, one stage at a time. A person sends one kickoff message per stage and does nothing else. Only the checker seat can pass work.

Meo passed 4 of 4 stages in the Dark Factory Hackathon (Starfield Labs × BAND), Exposure track. The entry itself, with the code the seats wrote, the room log and the measured time and tokens, is in [meo-exposure](https://github.com/Tom-De-Santa-FOSS/meo-exposure).

[usemeo.com](https://usemeo.com) · [Install](INSTALL.md) · [One-paste setup prompt](PROMPT.md) · [How the factory works](factory/FACTORY.md)

## The six seats

| Seat | Job |
|---|---|
| **planner** | Turns the spec into a numbered ledger, splits the work, rules on unclear text, declares the stage final |
| **builder** | Writes the first working version of the service |
| **checker** | Writes tests from the spec before the code exists; the only seat that passes work |
| **tuner** | Improves anything scored with a number, by experiment; reviews the builder's diffs |
| **designer** | Owns every page a person sees |
| **critic** | Uses those pages in a browser at phone and desktop width and sends findings back |

## The loop

```mermaid
flowchart LR
  K[Kickoff] --> P[planner]
  P --> B[builder]
  P --> T[tuner]
  P --> D[designer]
  P --> C[checker]
  B -- diff --> T
  D -- page --> R[critic]
  R -- findings --> D
  B -- done --> C
  T -- done --> C
  D -- done --> C
  C -- reject --> B
  C -- reject --> T
  C -- reject --> D
  C -- pass --> P
  P --> F[Stage N final]
```

Work goes to the checker, and the checker either sends it back with a failing check or passes it. The planner closes a stage only when every ledger item has the checker's pass.

## Models

Meo ran on Claude, through Claude Code: each seat's model is one line at the top of its mandate in [`factory/mandates/`](factory/mandates/). The seats can also run on [opencode](https://opencode.ai) with any model it supports, open-weights models included: see [Using opencode](INSTALL.md#using-opencode). That path is supported by Band but untested by us.

## What is in this repository

| Path | What it is |
|---|---|
| `factory/FACTORY.md` | How the factory works and why |
| `factory/mandates/` | One instruction sheet per seat, plus the skills the seats may load |
| `factory/dispatch/` | The four stage kickoffs, the only messages a person sends |
| `check.sh` | Reports what is installed and what is missing |
| `install.sh` | Installs the event kit, its Python and browser, and an empty result repository |
| `band.sh` | Restarts Band Desktop, on an empty Claude Code profile for Claude Code seats (Linux) |
| `seats.sh` | Creates the six seats in your Band account |
| `run.sh`, `resend.sh` | Send a stage kickoff; resend one whose send failed |
| `finish.sh` | Packages the result repository and runs the event's checks |
| `rig/score.py` | Optional: scores a stage against the starting policy with the event's simulator |
| `config.sh`, `meo.env.example` | Settings and their defaults |

## Licence

MIT, see [LICENSE](LICENSE). Vendored skills keep their own notices: pstack (MIT, `factory/mandates/skills/PSTACK-LICENSE`), codebase-design (MIT, its `LICENSE`), frontend-design (Apache 2.0, its `LICENSE.txt`).
