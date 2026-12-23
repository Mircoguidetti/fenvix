"""Makes the bench see registers declared inside generate blocks, without touching fase1/banco: a copy of vlib.cpp visits every scope
(vpiInternalScope) instead of the modules only, and `g[0].r` is also listed as `g_0.r`, the name the converter gives, when that is not ambiguous."""
import os
import re

NAME = "const std::string nome = vpi_get_str(vpiFullName, h);"   # parameters are not state, and a real one stops Verilator's VPI
OLD = "vpi_iterate(vpiModule, modulo)"
VISIT = "scorri(h, out);"   # an interface passed through a modport lists itself among its own scopes: without this the visit never ends
ONCE = """static std::vector<std::string> open_scopes;
            const std::string scope = vpi_get_str(vpiFullName, h);
            if (std::find(open_scopes.begin(), open_scopes.end(), scope) == open_scopes.end()) {
                open_scopes.push_back(scope); scorri(h, out); open_scopes.pop_back();
            }"""


def library(original, folder):
    """path of the changed copy of vlib.cpp"""
    with open(original) as h:
        text = h.read()
    if text.count(OLD) != 1 or text.count(NAME) != 1 or text.count(VISIT) != 1:
        raise ValueError("vlib.cpp has changed: the visit of the modules is not where it was")
    path = os.path.join(folder, "vlib_generate.cpp")
    with open(path, "w") as h:
        h.write("#include <algorithm>\n#include <string>\n#include <vector>\n" + text.replace(VISIT, ONCE).replace(OLD, "vpi_iterate(vpiInternalScope, modulo)").replace(NAME, "if (vpi_get(vpiType, h) == vpiRealVar || vpi_get(vpiType, h) == vpiParameter) { vpi_release_handle(h); continue; }\n            " + NAME))
    return path


def aliases(names):
    new = {}
    for n in names:
        a = re.sub(r"\[(-?\d+)\]", r"_\1", n)
        if a != n: new.setdefault(a, []).append(n)
    return {a: n[0] for a, n in new.items() if len(n) == 1 and a not in names}


def raw_state(self):
    """like ModelloVerilator.stato_grezzo, for names with a space (escaped) too"""
    regs, mems, self.cifre = {}, {}, {}
    for line in self.lib.vl_stato().decode().split("\n"):
        if not line: continue
        kind, rest = line[0], line[2:]
        if kind == "R":
            name, v = rest.rsplit(" ", 1)
            regs[name] = int(v, 16); self.cifre[name] = {len(v)}
        elif kind == "M":
            m = re.fullmatch(r"(.*?) (-?\d+) (-?\d+)((?: -?\d+:[0-9a-fA-F]+)*)", rest)
            words = dict(w.split(":") for w in m.group(4).split())
            mems[m.group(1)] = (int(m.group(2)), int(m.group(3)), {int(k): int(v, 16) for k, v in words.items()})
            self.cifre[m.group(1)] = {len(v) for v in words.values()}
    for d in (regs, mems):
        for a, n in aliases(d).items():
            d[a] = d[n]; self.cifre[a] = self.cifre[n]
    return regs, mems


def patch(B2):
    B2.V._PORTA = re.compile(B2.V._PORTA.pattern.replace(r"(\d+),(\d+)", r"(-?\d+),(-?\d+)"), B2.V._PORTA.flags)   # ports declared [3:-4]
    B2.V.ModelloVerilator.stato_grezzo = raw_state
