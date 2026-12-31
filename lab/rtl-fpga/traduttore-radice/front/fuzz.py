"""Random circuits through the translator and against Verilator.

  python3 -I fuzz.py COUNT SEED [PART/PARTS] [JOBS] [GENERATOR]     prints the circuits that are not equal, one reason for each kind of stop, and the totals
  python3 -I fuzz.py again FILE [PART/PARTS] [JOBS]                 the circuits of a list in github/, one SEED GENERATOR a line
A seed always gives the same circuit. The generators take turns: the six of casi/a-caso, gen_clocks, gen_order and gen_chain, that puts the others together. gen_corners,
gen_rare, gen_init, gen_zero, gen_first, those of the reviewers (REVIEWERS) and gen_moments come only when they are asked for; the last one is not made of chances, and it needs all of its seeds, `fuzz.py all SEED PART/PARTS JOBS moments`."""
import collections
import importlib
import os
import random
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "casi", "a-caso")]
import check  # noqa: E402
import gen_beyond  # noqa: E402
import gen_by_zero  # noqa: E402
import gen_lanes  # noqa: E402
import gen_ties  # noqa: E402
import gen_chain  # noqa: E402
import gen_clocks  # noqa: E402
import gen_closes  # noqa: E402
import gen_constants  # noqa: E402
import gen_corners  # noqa: E402
import gen_first  # noqa: E402
import gen_grid  # noqa: E402
import gen_loops  # noqa: E402
import gen_given  # noqa: E402
import gen_idle  # noqa: E402
import gen_init  # noqa: E402
import gen_mix  # noqa: E402
import gen_moments  # noqa: E402
import gen_order  # noqa: E402
import gen_parameters  # noqa: E402
import gen_rare  # noqa: E402
import gen_structure  # noqa: E402
import gen_twice  # noqa: E402
import gen_zero  # noqa: E402
import genera1  # noqa: E402
import genera2  # noqa: E402
import genera3  # noqa: E402

GENERATORS = {
    "clocks": lambda n, r: gen_clocks.module(n, r, 7),
    "order": lambda n, r: gen_order.module(n, r, 5),
    "structure": lambda n, r: gen_structure.module(n, r, 4),
    "expressions": lambda n, r: genera3.modulo(n, r, 6, stops=False),
    "constants": lambda n, r: gen_constants.module(n, r, 6),
    "parameters": lambda n, r: gen_parameters.module(n, r, 4),
    "indexes": lambda n, r: genera1.modulo(n, r, r.choice(["rv", "wv", "rm", "wm"]), 5 if r.random() < .5 else 2),
    "hard_indexes": lambda n, r: genera2.modulo(n, r, "mix3", 3),
    "chain": lambda n, r: gen_chain.module(n, r, piece),
}
TURNS = list(GENERATORS); GENERATORS["corners"] = lambda n, r: gen_corners.module(n, r, 5); GENERATORS["rare"] = lambda n, r: gen_rare.module(n, r, 6); GENERATORS["init"] = gen_init.module; GENERATORS["zero"] = gen_zero.module
GENERATORS["first"] = gen_first.module; GENERATORS["idle"] = gen_idle.module; GENERATORS["given"] = gen_given.module; GENERATORS["beyond"] = gen_beyond.module; GENERATORS["twice"] = gen_twice.module; GENERATORS["refused"] = gen_twice.refused; GENERATORS["mix"] = gen_mix.module
GENERATORS["by_zero"] = gen_by_zero.module; GENERATORS["lanes"] = gen_lanes.module; GENERATORS["ties"] = gen_ties.module; GENERATORS["closes"] = gen_closes.module; GENERATORS["grid"] = gen_grid.module; GENERATORS["loops"] = gen_loops.module; GENERATORS["moments"] = lambda n, r: gen_moments.module(n, r, int(n.split("_")[-1]))

REVIEWERS = {**dict.fromkeys(("gcase", "gev", "gjump", "glat", "gmix", "garr", "gblk", "gclk", "gcom", "gloop", "gpart", "x_cond", "x_jump", "x_lane"), "module"),
             **dict.fromkeys(("g_beh", "g_ev", "g_mem", "g_quiet", "g_smp", "g_sys", "n_arr", "n_arr2", "n_clk", "n_cpu", "n_half", "n_init", "n_tab", "n_wide", "a_jump", "b_types", "c_multi", "c_small", "h_idx", "e_std", "gx", "gy"), "make"),
             **dict.fromkeys(("m_lat", "m_rows", "m_idx", "m_hier", "m_glob", "m_cdc", "m_sig", "m_old", "m_oldw", "m_fsm", "m_wrap", "n_lat", "n_lat2", "n_lanes", "n_argc", "n_selc", "ka", "kb", "kc", "kd", "ke", "kf", "kg", "kh", "ki", "km", "kc_a", "i_port", "i_guard", "i_enum", "i_early", "i_mixed", "i_clk2", "i_pw", "n_pow", "hb", "hc", "hd", "hs", "hz", "g_d", "g_e", "y_deep", "y_mem", "y_nest", "z_arr", "z_dfg", "q_a", "q_b", "q_c", "q_d", "q_e", "q_f", "q_g", "q_h", "ra_clk", "ra_own", "ra_two", "b_gr", "b_gs", "b_gt", "pa_mix", "rb_a", "rb_b", "rb_c", "rb_d", "rb_e", "rb_g", "gz", "gy2", "va", "vb", "vc", "vd", "w_int", "w_sub", "w_fx", "w_str", "gc7", "xa", "xb", "b_wide", "d_part", "p_wide", "p_pos", "p_units", "p_table", "p_div", "p_mem", "p_mid", "p_begin", "p_ring", "p_start", "p_same", "p_soc", "p_odd", "r_const", "r_empty", "r_forms", "r_whole", "w16b", "c_gt", "c_gt2", "c_gt3", "s_core", "s_idle", "s_still", "s_wide", "za_f", "za_g", "za_p", "za_r", "za_w", "zb_mod", "zc_const", "zc_fp", "zc_hier", "zc_sel", "zc_two", "zc_x",
                             "zd_ini", "zd_ini2", "zd_mix", "zd_lat", "zd_blk", "zd_ff", "zd_set", "zd_hier", "zd_full", "zd_quiet", "zd_fn",
                             "ya_arr", "ya_ck", "ya_h", "ya_part", "ya_w", "yb_ports", "yb_places", "yb_lanes", "yb_forms", "yc_shared", "ze_ai", "ze_units", "ze_forms", "ze_acc", "ze_pipes", "ze_wait", "ze_flat", "zf_wires", "zf_reset", "zf_mixed", "zg_parts", "zg_rows", "zg_fields", "zg_next"), "text")}   # written by the reviewers of round 12, and kept as they were


def reviewer(kind):
    def make(name, r):
        sys.path.insert(1, os.path.join(HERE, "..", "casi", "round12", "generators")); m = importlib.import_module(kind)
        if REVIEWERS[kind] == "text": return m.make(name, r)
        text, clocks = m.module(name, r) if REVIEWERS[kind] == "module" else m.make(r, name)
        return f"//C {clocks if isinstance(clocks, str) else ','.join(f'{n}={p}@{f}' for n, (p, f) in clocks.items())}\n{text}"
    return make


for one in REVIEWERS: GENERATORS[one] = reviewer(one)


def piece(name, r):
    """a circuit of one of the other generators, the ones with clocks more often"""
    return GENERATORS[r.choice(["clocks", "order", "structure"] * 2 + [k for k in TURNS if k != "chain"])](name, r)


def circuit(seed, kind=None):
    """(name of the generator, name of the circuit, text)"""
    kind = kind or TURNS[seed % len(TURNS)]; name = f"case_{seed}"
    return kind, name, GENERATORS[kind](name, random.Random(f"{kind}{seed}"))


def main(a):
    part, parts = map(int, (a[2] if len(a) > 2 else "0/1").split("/")); kind = a[4] if len(a) > 4 else None
    if a[0] == "again":   # a list of circuits already seen: SEED GENERATOR
        with open(os.path.join(HERE, "..", "github", a[1])) as h: jobs = [(int(s), k) for s, k in map(str.split, h)]
    else: count, seed = len(gen_moments.ALL) if a[0] == "all" else int(a[0]), int(a[1]); jobs = [(s, kind) for s in range(seed, seed + count)]
    total, reasons, start, undefined = collections.Counter(), collections.Counter(), time.time(), 0; jobs = jobs[part::parts]
    with tempfile.TemporaryDirectory(prefix="fuzz_") as d, ThreadPoolExecutor(int(a[3]) if len(a) > 3 else os.cpu_count()) as pool:
        def one(job):
            s, kind = job; k, name, text = circuit(s, kind); f = os.path.join(d, name + ".sv")
            with open(f, "w") as h: h.write(text)
            clocks = text.partition("\n")[0][4:].strip() if text.startswith("//C ") else None   # a circuit that says its clocks gets those, as from a customer
            clocks, _, resets = clocks.partition(" ") if clocks else (None, None, "")   # and its resets, after a space
            outcome, text, seconds = check.apart(120, [f], name, resets.split() if clocks else None, clocks)
            if outcome == "no witness" and os.environ.get("ICARUS"):   # all the models of Verilator have the same mistake: another simulator says if our value is right
                asked = subprocess.run([sys.executable, "-I", os.path.join(HERE, "witness.py"), f, name, clocks or "-", text.rpartition("NOBODY SAYS ")[2].replace(", ", ",")], capture_output=True, text=True, timeout=600); text = f"{(asked.stdout or asked.stderr[-200:]).strip()} | {text}"
                if not asked.returncode: outcome = "same as another simulator"
            return s, k, outcome, text, seconds
        for s, k, outcome, text, seconds in pool.map(one, jobs):
            total[k, outcome] += 1; undefined += outcome == "same" and "does not define" in text; reason = re.sub(r"^[^ ]*\d[^ ]*:|\d+", "#", text)[:90]; reasons[reason] += outcome == "stop"
            if outcome not in ("same", "stop") or outcome == "stop" and reasons[reason] == 1: print("CASE", s, k, "|", f"{outcome}: {text[:300]}", f"| {seconds}s", flush=True)
    for r, n in reasons.most_common(25):
        if n: print("REASON", n, r)
    for k in GENERATORS:
        if any(x == k for x, _ in total): print("COUNT", k, {o: n for (x, o), n in sorted(total.items()) if x == k})
    print("COUNT", dict(sum((collections.Counter({o: n}) for (_, o), n in total.items()), collections.Counter())), f"| {undefined} of the equal ones with values that Verilator does not define | {' '.join(a[:2])}: {len(jobs)} circuits in {time.time() - start:.0f} s")
    return 1 if any(o in check.FAILED for _, o in total) else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
