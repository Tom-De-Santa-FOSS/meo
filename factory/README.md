# Exposure, built by Meo

It just works, we checked

- **Factory:** Meo, six agent seats in one Band room.
- **Track:** exposure.
- **Seats:** planner, builder, checker, tuner, designer, critic. Each mandate names its harness, model and effort.

No person wrote, edited or reviewed anything under `stage-1/` to `stage-4/`. The person's part was one kickoff message per stage.

## How to read this repository

| Path | What it is |
|---|---|
| `FACTORY.md` | How the factory works and how it catches bad work. Start here. |
| `mandates/` | One standing instruction sheet per seat. They name no task; the task arrives in the kickoff. |
| `stage-1/` to `stage-4/` | One complete service per stage, each with its `Dockerfile` and `RUN.md`. A later folder is a copy of the earlier one, extended. |
| `room.json` | The room log downloaded from Band, unchanged. |
| `usage.json` | Tokens used by the seats, per model, from `harness usage`. |

The ledger, decisions and lessons files the seats kept are in the repository too; the planner names them in the room.

## Run a stage

Each stage folder is self-contained. Follow its `RUN.md`; nothing is fetched at run time. With the event kit:

```sh
python -m harness run --track exposure --repo <this repository> --all
```
