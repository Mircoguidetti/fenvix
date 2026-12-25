"""Judges circuits with a copy of the library of Verilator where a write that goes past the last word of a wide vector is lost, instead of landing on the variable that comes after it in memory. A circuit
that is "different" with the library as it is and "same" with this one is not a mistake of the translator: Verilator had written over its own variables. The Verilator of the project is not touched.

  python3 -I guarded.py FILE.sv:TOP ..."""
import os
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import check  # noqa: E402

real = subprocess.run


def library(folder):
    """a copy of the headers in `folder`/include, with the guards"""
    root = real([os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator"), "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip(); shutil.copytree(root + "/include", folder + "/include")
    path = folder + "/include/verilated_types.h"; text = open(path).read()
    for const in "", "const ":
        old = f"    {const}EData& operator[](size_t index) {const}VL_MT_SAFE {{ return m_storage[index]; }}\n"; assert old in text
        text = text.replace(old, f"    {const}EData& operator[](size_t index) {const}VL_MT_SAFE {{ static thread_local EData lost; if (index >= N_Words) {{ lost = 0; return lost; }} return m_storage[index]; }}\n", 1)
    with open(path, "w") as h: h.write(text)
    path = folder + "/include/verilated_funcs.h"; text = open(path).read()
    for name, value in ("_vl_insert_WI", "ld"), ("_vl_insert_WW", "lwp"):
        k = text.index("{", text.index(f"inline void {name}(")) + 1
        text = text[:k] + f"""
    if (rbits) {{
        const int nw = VL_WORDS_I(rbits); if (lbit < 0 || lbit / 32 >= nw) return;
        if (hbit / 32 >= nw) {{
            VlWide<4096> b{{}}; for (int i = 0; i < nw; ++i) b[i] = iowp[i];
            {name}(b, {value}, hbit, lbit, 0); for (int i = 0; i < nw; ++i) iowp[i] = b[i];
            if (rbits % 32) iowp[nw - 1] &= VL_MASK_E(rbits % 32);
            return;
        }}
    }}
""" + text[k:]
    with open(path, "w") as h: h.write(text)


def main(names):
    bad = 0; folder = tempfile.mkdtemp(prefix="guarded_")
    try:
        library(folder); check.CACHE = folder + "/cache"; os.makedirs(check.CACHE)

        def run(command, **given):
            done = real(command, **given)
            if "--getenv" in command: done.stdout = folder + "\n"
            return done
        bench.subprocess = type("Subprocess", (), {**{k: getattr(subprocess, k) for k in dir(subprocess)}, "run": staticmethod(run)})
        for x in names: path, top = x.split(":"); outcome, text = check.judge([os.path.abspath(path)], top)[:2]; bad += outcome not in ("same", "two answers"); print(top, "|", outcome, "|", text[:200], flush=True)
    finally: shutil.rmtree(folder, ignore_errors=True)
    return 1 if bad else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
