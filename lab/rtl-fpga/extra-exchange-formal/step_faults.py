#!/usr/bin/env python3
"""The faults of jobs.py on the proofs by induction: with the fault in the design, the proof must break. Usage: step_faults.py JOB [-j N] [--all] [fault ...]
Without --all: only those that the bounded check (run.py --faults) has not already seen. Results: results/step-faults.tsv.
"SEEN by a_x": the property meant for the fault is no longer provable. "SEEN by i_y, not by a_x": the proof breaks earlier, in one of the inner properties on which a_x rests."""
import concurrent.futures as cf, subprocess, sys, time
from pathlib import Path
import jobs as J

HERE = Path(__file__).resolve().parent
# where one question for all the properties takes too long: the inner property that the broken line should break
HINTS = {("send-ind", "line-head"): "i_t_z1", ("send-ind", "h-lot"): "i_t_z1", ("send-ind", "cr-zero"): "i_t_z1", ("send-ind", "crc"): "i_t_z3",
         ("send-ind", "cr-n"): "i_crn,i_cr_in,i_t_cm", ("send-ind", "aw-place"): "i_c1,i_tail",
         **{("recv-ind8", k): v for k, v in {"quiet-stays": "i_off,i_out", "ar-known": "i_cb,i_cp", "ar-4k": "i_arl", "tail-true": "i_told", "head-to-true": "i_fair3,i_room", "ar-place": "i_reqt,i_cpos", "ar-told": "i_reqt,i_cpos", "head-from": "i_tail,i_mpos", "only-good": "i_c1", "o-data": "i_q4", "o-head": "i_ld2,i_lx", "o-place": "i_r1p,i_q4", "o-checked": "i_lp", "o-session": "i_q5", "head-msg": "i_ph,i_told", "crc-step": "i_ms", "cred-all": "i_c", "cred": "i_c"}.items()}}


def table(path):
    return {x.split("\t")[0]: x for x in path.read_text().splitlines()[1:]} if path.exists() else {}


def one(job, f):
    t = time.time()
    p = subprocess.run([sys.executable, "ind.py", job, "--fault", f["name"], "-j", "1", "-t", "300", "-s", "bitwuzla", "--hint", HINTS.get((job, f["name"]), "")], cwd=HERE, capture_output=True, text=True)
    seen = [x for x in p.stdout.splitlines() if x.startswith("SEEN")]
    return f, seen[0] if seen else [x for x in p.stdout.splitlines() if x.startswith("NOT SEEN")][0] if "NOT SEEN" in p.stdout else "UNKNOWN " + (p.stdout + p.stderr)[-80:].replace("\n", " "), time.time() - t


def main():
    a, n, every = sys.argv[1:], 4, "--all" in sys.argv
    if "-j" in a:
        i = a.index("-j"); n = int(a[i + 1]); del a[i:i + 2]
    a = [x for x in a if x != "--all"]
    done = table(HERE / "results" / "faults.tsv")
    todo = [f for f in J.FAULTS if f["job"] == a[0] and (f["name"] in a[1:] if a[1:] else every or "\tFAIL\t" not in done.get(f"{a[0]}--{f['name']}", ""))]
    out, bad = HERE / "results" / "step-faults.tsv", 0
    old = table(out)
    with cf.ThreadPoolExecutor(n) as ex:
        for r in cf.as_completed([ex.submit(one, a[0], f) for f in todo]):
            f, res, s = r.result()
            bad += not res.startswith("SEEN")
            old[f"{a[0]}--{f['name']}"] = line = f"{a[0]}--{f['name']}\t{f['expect']}\t{res}\t{s:.0f}"
            print(line, flush=True)
            out.write_text("fault\tmust be seen by\tresult\tseconds\n" + "\n".join(old[k] for k in sorted(old)) + "\n")
    print(f"{len(todo)} faults, {bad} not seen")
    return bad != 0


if __name__ == "__main__":
    sys.exit(main())
