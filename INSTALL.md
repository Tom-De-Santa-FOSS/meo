# Install and run Meo

This sets up the six seats on your machine and runs the Exposure track of the Starfield × BAND Dark Factory kit, one stage at a time.

Steps marked **[you]** need a person: signing in, approving permissions, and sending kickoffs. Band accepts changes to agents and rooms only from a person's terminal, so `band.sh`, `seats.sh`, `run.sh` and `resend.sh` must run in your own terminal, not inside an agent.

All paths below are the defaults. To change them, copy `meo.env.example` to `meo.env` and edit it.

| Setting | Default |
|---|---|
| Work folder (`MEO_HOME`) | `/var/tmp/meo` |
| Event kit (`MEO_KIT`) | `/var/tmp/meo/kit` |
| Result repository | `/var/tmp/meo/run/result` |
| Check reports | `/var/tmp/meo/run/checks` |
| Empty Claude Code profile for the seats (`MEO_PROFILE`) | `~/.claude-meo` |

## 1. Prerequisites

- **Linux, 64-bit x86.** The scripts were run on Linux. `band.sh` and `run.sh` read `/proc`, so macOS is untested.
- **git**
- **Docker**, with the daemon running. The checks build each stage in Docker.
- **uv**, or **Python 3.12 or newer**. Python only runs the event's checks; the seats choose the service's language.
- **Claude Code** (`claude`), and a Claude account or API key it can sign in with.
- **[you] Band Desktop and a Band account.** Install it from [docs.band.ai/band-desktop/install](https://docs.band.ai/band-desktop/install) and sign in through its setup wizard (**Connect to Band**). Band Desktop installs the `band` command and its daemon. Check:

  ```sh
  band daemon status      # daemon running (v...)
  ```

## 2. Get Meo and check what is missing

```sh
git clone https://github.com/Tom-De-Santa-FOSS/meo.git
cd meo
./check.sh
```

`check.sh` changes nothing. Each `MISSING` line says what to do.

## 3. Install the kit and the checks

```sh
./install.sh
```

It clones the event kit into `/var/tmp/meo/kit`, creates a Python with the harness and Chromium, writes the `factory-python` command into `~/.local/bin`, and creates the empty result repository `/var/tmp/meo/run/result`. It is safe to run again.

The seats call `factory-python` by name, so `~/.local/bin` must be on `PATH` in the terminal you start Band from. `install.sh` tells you if it is not.

## 4. [you] Sign in the seats' Claude Code profile

The seats run on an empty Claude Code profile, so nothing from your own setup reaches them.

```sh
CLAUDE_CONFIG_DIR=$HOME/.claude-meo claude
```

Inside Claude Code, run `/login`, finish signing in, then `/exit`.

## 5. [you] Restart Band on that profile

In your own terminal, from the `meo` folder:

```sh
./band.sh
```

It closes Band Desktop and starts it again with the empty profile, then lists your agents. It ends with `Band is running on the clean profile.`

## 6. [you] Create the six seats

```sh
./seats.sh
```

It creates `planner`, `builder`, `checker`, `tuner`, `designer` and `critic` in your Band account, each a Claude Code runtime working in the result repository, with its mandate as instructions and the model and effort written at the top of that mandate. Seats that already exist are skipped.

Then, in Band Desktop, open each seat's **Permissions** page and let it run shell commands, git and Docker and edit files without asking. The seats work unattended: a permission prompt nobody answers stalls the stage.

Run `./check.sh` again. Every line should be `ok`.

## 7. [you] Send a stage kickoff

```sh
./run.sh 1
```

It checks everything first and sends nothing if a check fails. Then it asks `Send the stage 1 kickoff now? [y/N]`. On `y`, stage 1 only:

1. copies `factory/mandates/seat-settings.json` and the skills in `factory/mandates/skills/` into the seats' profile,
2. gives each seat its mandate, model and effort, and restarts it,
3. creates one room with all six seats and you, and saves its id in `/var/tmp/meo/run/room`,
4. sends `factory/dispatch/stage-1.txt`, with your paths filled in, to the planner.

Then leave Band and the result repository alone. The stage is done when the planner commits `Stage 1 final`:

```sh
git -C /var/tmp/meo/run/result log --oneline -1
```

Stages 2, 3 and 4 go the same way, into the same room, each after the one before it is final:

```sh
./run.sh 2
```

`run.sh` sends each stage at most once. A second kickoff would be a person steering the seats.

## 8. Check a stage yourself

The kit's harness builds a stage folder and runs the shipped checks. `--mode isolated` runs them the way they are graded: no network, limited processor and memory. `--out` must be a new folder.

```sh
cd /var/tmp/meo/kit
factory-python -m harness run --track exposure --repo /var/tmp/meo/run/result --stage 1 --mode isolated --out /var/tmp/meo/run/checks/stage-1-mine
```

Use `--all` instead of `--stage 1` to check every stage folder. The first isolated run installs the runner and browser in Docker and takes longer.

## 9. [you] Finish

After stage 4 is final, download the room log in Band Desktop (the room's menu, **Download**, **Full transcript**) and save it as `/var/tmp/meo/run/result/room.json`. Then:

```sh
./finish.sh
```

It copies `factory/README.md`, `factory/FACTORY.md` and `factory/mandates/` into the result repository, writes `usage.json`, runs the kit's offline check, searches for machine paths and your handle, and runs every stage's checks in graded mode. It commits nothing.

## Optional: score a stage

`rig/score.py` plays the event's simulator against a stage and against the same stage forced to the starting policy, in Docker. It assumes a Python service whose planning code is `app/planner.py`; see its `--module` and `--baseline-line` options.

```sh
MEO_KIT=/var/tmp/meo/kit factory-python rig/score.py /var/tmp/meo/run/result --stage 1
```

## Troubleshooting

| You see | Do this |
|---|---|
| `Sign in first: CLAUDE_CONFIG_DIR=...` | Step 4. |
| `Band Desktop not found at ...` | Set `BAND_APP` in `meo.env` to the `band-desktop` program or your AppImage. |
| `WARNING: the Band daemon is not on the clean profile.` | Quit Band Desktop fully, including any background service, and run `./band.sh` again. |
| `Band did not start in 90 seconds.` | Run `./band.sh` again. On Wayland, see Band's [troubleshooting page](https://docs.band.ai/band-desktop/troubleshooting); `BAND_LD_PRELOAD` passes libraries to preload. |
| `factory-python is missing` or not on `PATH` | Run `./install.sh`, add `~/.local/bin` to `PATH`, then `./band.sh` again so Band sees it. |
| Playwright cannot start Chromium | Install the browser's system libraries: `factory-python -m playwright install --with-deps chromium` (asks for sudo). |
| `not all six seats are Connected` | Seats can show `Failed` for about a minute after a restart. Wait, then run `./run.sh N` again. |
| `a seat was active in the last 2 minutes` | Wait until the seats are quiet. |
| `stage N was already attempted` or `THE SEND FAILED` | Look in the room. If the kickoff is not there, run `./resend.sh N`. Never send one twice. |
| A seat stops mid-stage | Seats do not resume after a usage limit or a shutdown. Make sure a stage has an uninterrupted usage window before you start it. |
