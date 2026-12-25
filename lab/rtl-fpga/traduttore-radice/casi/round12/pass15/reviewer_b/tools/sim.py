"""sim.py FILE TOP 'port=value,...;...' OUT,OUT  : prints outputs after each eval, for several versions of Verilator"""
import subprocess, sys, os, tempfile, shutil
f, top, steps, outs = sys.argv[1:5]; f = os.path.abspath(f)
V = [("customer", []), ("-O0", ["-O0"]), ("-O3", ["-O3"]), ("public", ["--public-flat-rw", "-fno-life-post"])]
for name, opt in V:
    d = tempfile.mkdtemp()
    body = "".join("".join(f"t->{a.split('=')[0]}={a.split('=')[1]};" for a in s.split(",") if a) + 't->eval();' + "".join(f'printf("{o}=%llx ",(unsigned long long)t->{o});' for o in outs.split(",")) + 'printf("| ");\n' for s in steps.split(";"))
    open(d + "/m.cpp", "w").write(f'#include "V{top}.h"\n#include <cstdio>\nint main(){{auto*t=new V{top};{body}puts("");}}')
    r = subprocess.run(["verilator" if shutil.which("verilator") else os.environ["FNX_STRUMENTI"] + "/inst/bin/verilator", "--cc", "--exe", "--build", "--x-initial", "0", "--x-assign", "0", "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", *opt, "--top-module", top, "-MAKEFLAGS", "OPT_GLOBAL=-O0 OPT_FAST=-O0 OPT_SLOW=-O0", "-Mdir", d + "/o", "-o", "x", f, d + "/m.cpp"], capture_output=True, text=True)
    if r.returncode: print(name, r.stderr[-600:]); continue
    print(f"{name:9}", subprocess.run([d + "/o/x"], capture_output=True, text=True).stdout.strip()); shutil.rmtree(d)
