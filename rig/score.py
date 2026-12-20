"""Play the event's simulator against a stage folder and against the same folder forced to
the starting policy. Usage: score.py <repo> --stage N [--seeds 5] [--baseline-line "..."]

The baseline copy is the candidate with one line appended to its planning module, so the
number depends on the candidate's own starting-policy function being right."""
import argparse, importlib, json, os, pathlib, shutil, subprocess, sys, tempfile, time

KIT = pathlib.Path(os.environ.get("MEO_KIT", "/var/tmp/meo/kit")) / "challenges/exposure/test"
sys.path.insert(0, str(KIT))
import held  # noqa: E402
import httpx  # noqa: E402


def serve(folder, name, port):
    subprocess.run(["docker", "build", "-q", "-t", name, str(folder)], check=True, stdout=subprocess.DEVNULL)
    subprocess.run(["docker", "rm", "-f", name], capture_output=True)
    subprocess.run(["docker", "run", "-d", "--rm", "--name", name, "--cpus", "2", "--memory", "3g",
                    "-p", f"127.0.0.1:{port}:8080", name], check=True, stdout=subprocess.DEVNULL)
    url = f"http://127.0.0.1:{port}"
    for _ in range(120):
        try:
            if httpx.get(url + "/health", timeout=1).status_code == 200:
                return url
        except httpx.HTTPError:
            pass
        time.sleep(0.5)
    raise SystemExit(f"{name} never became healthy")


def play(sim, url, quarter, stage):
    service = sim.Http(url)
    try:
        world = sim.World(quarter, service, stage)
        result = world.play()
        sim.audit(world)
        return result.loss, service.slowest, None
    except sim.WorldError as error:
        return None, service.slowest, str(error)[:200]
    finally:
        service.close()


def main():
    p = argparse.ArgumentParser()
    p.add_argument("repo"); p.add_argument("--stage", type=int, required=True)
    p.add_argument("--seeds", type=int, default=5)
    p.add_argument("--module", default="app/planner.py")
    p.add_argument("--baseline-line", default="choose_upgrades = baseline")
    p.add_argument("--out", default="score.json")
    a = p.parse_args()
    sim = importlib.import_module(f"world_{a.stage}")
    work = pathlib.Path(tempfile.mkdtemp(prefix="exposure-score-"))
    subprocess.run(["git", "clone", "-q", a.repo, str(work / "cand")], check=True)
    cand = work / "cand" / f"stage-{a.stage}"
    base = work / "base"; shutil.copytree(cand, base)
    with open(base / a.module, "a", encoding="utf-8") as f:
        f.write(f"\n{a.baseline_line}\n")
    names = (f"rig-cand-{a.stage}", f"rig-base-{a.stage}")
    try:
        cu, bu = serve(cand, names[0], 28481), serve(base, names[1], 28482)
        quarters = [(f"seed {s}", sim.make_quarter(s)) for s in range(1, a.seeds + 1)]
        quarters.append(("largest", sim.make_quarter(99, **sim.largest())))
        rows = []
        for label, q in quarters:
            loss, slow, err = play(sim, cu, q, a.stage)
            start, _, berr = play(sim, bu, q, a.stage)
            score = held.quarter_score(loss, start) if loss is not None and start else 0.0
            rows.append({"quarter": label, "loss": loss, "start_loss": start, "score": score,
                         "slowest": round(slow, 3), "error": err, "baseline_error": berr})
            print(f"{label}: loss {loss} start {start} score {score} slowest {slow:.3f}s {err or ''} {berr or ''}")
        mean = round(sum(r["score"] for r in rows) / len(rows), 1)
        print(f"mean score {mean}  slowest {max(r['slowest'] for r in rows)}s")
        json.dump({"stage": a.stage, "mean": mean, "rows": rows}, open(a.out, "w"), indent=1)
    finally:
        for n in names:
            subprocess.run(["docker", "rm", "-f", n], capture_output=True)
        shutil.rmtree(work, ignore_errors=True)


main()
