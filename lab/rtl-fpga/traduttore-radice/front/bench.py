"""The judge: the original files compiled by Verilator, not changed, and the FNX-IR run by the interpreter of the project, side by side.
At every active tick all the outputs (before the clock edge) and all the registers and memories (after it) are compared, bit by bit; a value that differs is
listed and then set to Verilator's, so that one error does not hide another. In half of the runs the registers start every tick from random values: the
circuit is compared also in states that random inputs would never reach."""
import ctypes
import glob
import hashlib
import os
import random
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "n5-clock", "fnxir2"))
import abbassa  # noqa: E402
import interprete as interpreter1  # noqa: E402
import interprete2 as interpreter2  # noqa: E402
from tree import NoReference  # noqa: E402

LIBRARY = r"""
#include "Vt__pch.h"
%(files)s
namespace {
template <class T> void out(uint32_t*& p, const T& v) { if constexpr (sizeof(T) <= 4) { *p++ = static_cast<uint32_t>(v); } else { *p++ = static_cast<uint32_t>(v); *p++ = static_cast<uint32_t>(v >> 32); } }
template <std::size_t N> void out(uint32_t*& p, const VlWide<N>& v) { for (std::size_t i = 0; i < N; ++i) *p++ = v[i]; }
template <class T, std::size_t N> void out(uint32_t*& p, const VlUnpacked<T, N>& v) { for (std::size_t i = 0; i < N; ++i) out(p, v[i]); }
template <class T> void in(const uint32_t*& p, T& v) { if constexpr (sizeof(T) <= 4) { v = static_cast<T>(*p++); } else { v = p[0] | static_cast<uint64_t>(p[1]) << 32; p += 2; } }
template <std::size_t N> void in(const uint32_t*& p, VlWide<N>& v) { for (std::size_t i = 0; i < N; ++i) v[i] = *p++; }
template <class T, std::size_t N> void in(const uint32_t*& p, VlUnpacked<T, N>& v) { for (std::size_t i = 0; i < N; ++i) in(p, v[i]); }
}
extern "C" {
void* make() { auto* c = new VerilatedContext; c->fatalOnError(false); c->assertOn(false); return new Vt{c, "TOP"}; }
void eval(void* m) { static_cast<Vt*>(m)->eval(); }
void settle(void* m) { auto* r = static_cast<Vt*>(m)->rootp; bool more = Vt___024root___eval_stl(r, 1); for (int i = 0; more && i < 100; ++i) more = Vt___024root___eval_stl(r, 0); }
void inputs(void* m, const uint32_t* p) { auto* r = static_cast<Vt*>(m)->rootp; auto& T = *r->vlSymsp; (void)T; %(inputs)s }
void outputs(void* m, uint32_t* p) { auto& T = *static_cast<Vt*>(m)->rootp->vlSymsp; (void)T; %(outputs)s }
void state(void* m, uint32_t* p) { auto& T = *static_cast<Vt*>(m)->rootp->vlSymsp; (void)T; %(state)s }
void set_state(void* m, const uint32_t* p) { auto& T = *static_cast<Vt*>(m)->rootp->vlSymsp; (void)T; %(set)s }
}
"""


def run(cmd, **k):
    r = subprocess.run(cmd, capture_output=True, text=True, errors="replace", **k)
    if r.returncode: raise NoReference("the C++ of Verilator does not compile: " + next((l for l in r.stderr.split("\n") if "error" in l), r.stderr[-200:])[:200])


def runtime(cache):
    """the runtime of Verilator, compiled once: (include options, precompiled header, library)"""
    root = subprocess.run([os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator"), "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip()
    include = [f"-I{root}/include", f"-I{root}/include/vltstd"]
    folder = os.path.join(cache, "runtime-" + hashlib.sha1((root + " ".join(FLAGS)).encode()).hexdigest()[:10]); lib = os.path.join(folder, "libruntime.so")
    if not os.path.exists(lib):
        work = f"{folder}.{os.getpid()}"; os.makedirs(work)
        with open(os.path.join(work, "header.h"), "w") as h: h.write('#include "verilated.h"\n#include "verilated_dpi.h"\n')
        run(["g++", *FLAGS, *include, "-x", "c++-header", os.path.join(work, "header.h"), "-o", os.path.join(work, "header.h.gch")])
        run(["g++", *FLAGS, *include, "-shared", *(f"{root}/include/{x}.cpp" for x in ("verilated", "verilated_dpi", "verilated_threads")), "-pthread", "-o", os.path.join(work, "libruntime.so")])
        try: os.rename(work, folder)
        except OSError: subprocess.run(["rm", "-rf", work])   # another run has made it first
    return include, os.path.join(folder, "header.h"), lib


FLAGS = ["-std=c++17", "-fcoroutines", "-O0", "-fPIC", "-fno-gnu-unique"]


def pretty(name):
    """AstNode::prettyName of Verilator"""
    name = name.replace("->", ".")
    name = re.sub(r"__(BRA|KET|DOT|PVT)__", lambda m: {"BRA": "[", "KET": "]", "DOT": ".", "PVT": ""}[m.group(1)], name)
    return re.sub(r"__0([0-9A-Fa-f]{2})", lambda m: chr(int(m.group(1), 16)), name)


class Members:
    """where a variable of the tree lives in the C++ model"""

    def __init__(self, folder):
        self.found = {}
        with open(os.path.join(folder, "Vt__Syms.h")) as h: text = h.read()
        self.top = "T.vlInst" if "vlInst.TOP" in text else "T"
        for kind, scope in re.findall(r"^\s+(Vt_\w+)\s+(TOP\w*);", text, re.M):
            inside = "" if scope == "TOP" else pretty(scope[5:]) + "."
            for c, path in self.members(os.path.join(folder, kind + ".h")): self.found.setdefault(inside + pretty(c), []).append(f"{self.top}.{scope}.{path}")

    @staticmethod
    def members(path):
        """[(name, how to reach it)] of the variables of a class; some of them are inside structs"""
        with open(path) as h: lines = h.read().split("\n")
        open_, out = [], []
        for l in lines:
            if re.match(r"\s+(?:struct|union) .*\{$|\s+(?:struct|union) \{$", l): open_.append(len(out)); continue
            m = re.match(r"\s+\}(?: (\w+))?;$", l)
            if m and open_:
                first = open_.pop()
                if m.group(1): out[first:] = [(c, f"{m.group(1)}.{p}") for c, p in out[first:]]
                continue
            m = re.match(r"\s+(?:VL_\w+\(&?\(?(\w+)|(?:::)?(?:CData|SData|IData|QData|VlWide<\d+>|VlUnpacked<.*>)(?:/\*[-\d:]*\*/)? (\w+);)", l)
            if m: c = m.group(1) or m.group(2); out.append((c, c))
        return out

    def place(self, name, original):
        """C++ expression; None if Verilator has removed the variable or if two have the same name"""
        c = self.found.get(name, [])
        if len(c) > 1: c = [x for x in c if re.search(r"(?:\.|__DOT__|__PVT__)" + re.escape(original) + "$", x)]
        return c[0] if len(c) == 1 else None


class Layout:
    """how a list of variables is written in a buffer of 32-bit words"""

    def __init__(self, shapes):
        self.fields, at = [], 0
        for s in shapes:
            n = 1 if s.width <= 32 else 2 if s.width <= 64 else (s.width + 31) // 32
            self.fields.append((at, n, s.words(), s.width)); at += n * s.words()
        self.size = max(at, 1); self.buffer = (ctypes.c_uint32 * self.size)()

    def get(self):
        data = memoryview(self.buffer).cast("B")
        return [[int.from_bytes(data[4 * (at + i * n):4 * (at + (i + 1) * n)], "little") for i in range(words)] for at, n, words, _ in self.fields]

    def put(self, values):
        data = memoryview(self.buffer).cast("B")
        for (at, n, words, _), v in zip(self.fields, values):
            for i in range(words): data[4 * (at + i * n):4 * (at + (i + 1) * n)] = v[i].to_bytes(4 * n, "little")


class Reference:
    def __init__(self, folder, net, fnx, clocks, cache):
        tree = net.tree; members = Members(folder)
        self.clocks = clocks; self.inputs = [(n, net.shape(v)) for v, n in net.inputs.items()]; self.outputs = [(n, net.shape(v)) for v, n in net.outputs.items()]
        where = {v: members.place(n, d.get("origName", "")) for v, (n, d) in tree.variables.items()}
        kept = {v for v, _ in net.state_ids} | set(net.memory_ids)
        self.state = [v for v in kept if where[v] and not fnx.regs.get(net.state_ids.get((v, 0)), {}).get("interno")]; self.state.sort(key=lambda v: net.names[v])
        self.missing = sorted(net.names[v] for v in kept if v not in self.state)
        self.ins, self.outs, self.layout = Layout([s for _, s in self.inputs]), Layout([s for _, s in self.outputs]), Layout([net.shape(v) for v in self.state])
        ports = {n: where[v] for v, n in [*net.inputs.items(), *net.outputs.items()]}
        if None in ports.values(): raise NoReference("a port is not in the C++ of Verilator")
        text = LIBRARY % {"files": "\n".join(f'#include "{os.path.basename(f)}"' for f in sorted(glob.glob(os.path.join(folder, "*.cpp"))) if not f.endswith("bench.cpp")),
                          "inputs": " ".join(f"in(p, {ports[n]});" for n, _ in self.inputs), "outputs": " ".join(f"out(p, {ports[n]});" for n, _ in self.outputs),
                          "state": " ".join(f"out(p, {where[v]});" for v in self.state), "set": " ".join(f"in(p, {where[v]});" for v in self.state)}
        with open(os.path.join(folder, "bench.cpp"), "w") as h: h.write(text)
        include, header, lib = runtime(cache); path = os.path.join(folder, "bench.so")
        run(["g++", *FLAGS, "-include", header, "-shared", f"-I{folder}", *include, os.path.join(folder, "bench.cpp"), lib, f"-Wl,-rpath,{os.path.dirname(lib)}", "-o", path])
        self.lib = ctypes.CDLL(path, mode=ctypes.RTLD_LOCAL); self.lib.make.restype = ctypes.c_void_p
        for f in ("eval", "settle", "inputs", "outputs", "state", "set_state"): getattr(self.lib, f).argtypes = [ctypes.c_void_p] + ([ctypes.c_void_p] if f not in ("eval", "settle") else [])

    def start(self):
        self.model = self.lib.make(); self.now = {n: 0 for n, _ in self.inputs}; self.send()

    def send(self, **values):
        self.now.update(values); self.ins.put([[self.now[n]] for n, _ in self.inputs]); self.lib.inputs(self.model, self.ins.buffer); self.lib.eval(self.model)

    def read_outputs(self): self.lib.outputs(self.model, self.outs.buffer); return {n: v[0] for (n, _), v in zip(self.outputs, self.outs.get())}

    def read_state(self): self.lib.state(self.model, self.layout.buffer); return self.layout.get()

    def write_state(self, values): self.layout.put(values); self.lib.set_state(self.model, self.layout.buffer); self.lib.settle(self.model)


def level(period, phase, t): return int(t >= phase and (t - phase) // (period // 2) % 2 == 0)


def edges(clocks, t):
    out = set()
    for n, (p, f) in clocks.items():
        a, b = level(p, f, t - 1), level(p, f, t)
        if a != b: out.add(n if b else n + "~")
    return out


class Version2:
    """the interpreter of FNX-IR 2, or of the version 1 that abbassa.py makes from it"""

    def __init__(self, fnx, lowered):
        self.fnx, self.lowered = fnx, None
        if lowered:
            self.lowered, info = abbassa.abbassa(fnx)
            import banco2
            self.i = banco2.InterpreteV0Abbassato(interpreter1.Interprete(self.lowered, "tabella"), info["attivi"], info["periodo_comune"])
            self.inner = self.i.i; names = {d["nome"]: k for k, d in self.lowered.regs.items()}; mems = {d["nome"]: k for k, d in self.lowered.mems.items()}
            self.regs = {k: names[d["nome"]] for k, d in fnx.regs.items()}; self.mems = {k: mems[d["nome"]] for k, d in fnx.mems.items()}
        else: self.i = self.inner = interpreter2.Interprete2(fnx); self.regs = {k: k for k in fnx.regs}; self.mems = {k: k for k in fnx.mems}


def combinational(fnx, values):
    """outputs of a circuit without registers"""
    from ops import OPS
    v = {i: values[n] for i, n, _ in fnx.ingressi}
    for i, (op, w, args, numbers) in fnx.nodi.items(): v[i] = OPS[op][2](w, [fnx.larghezze[a] for a in args], [v[a] for a in args], numbers)
    return {n: v[i] for n, i in fnx.uscite}


def random_value(r, w):
    """a value of w bits; zero, all ones, the smallest and the largest signed number and the values near them come up often"""
    k = r.random()
    if k < 0.65: return r.getrandbits(w)
    if k < 0.75: return r.getrandbits(w) & r.getrandbits(w) & r.getrandbits(w)
    return (r.choice((0, 0, 0, 1 << w, 1 << w, 1 << w - 1)) + r.choice((0, 0, 0, 1, -1, 2, -2))) & (1 << w) - 1


class Side:
    """one translation while it runs"""

    def __init__(self, ref, net, fnx, lowered):
        self.ref, self.net, self.fnx = ref, net, fnx
        self.v2 = Version2(fnx, lowered) if fnx.regs or fnx.mems else None

    def outputs(self, inputs):
        if self.v2: self.v2.i.imposta(inputs); return self.v2.i.valuta()
        return combinational(self.fnx, {**{n: 0 for n in self.ref.clocks}, **inputs})

    def value(self, v, j):
        """register or element of memory; None if this translation does not have it"""
        if v in self.net.memory_ids: return self.v2.inner.M[self.v2.mems[self.net.memory_ids[v]]][j]
        i = self.net.state_ids.get((v, j)); return None if i is None else self.v2.inner.R[self.v2.regs[i]]

    def put(self, v, j, x):
        if v in self.net.memory_ids: self.v2.inner.M[self.v2.mems[self.net.memory_ids[v]]][j] = x
        elif (v, j) in self.net.state_ids: self.v2.inner.R[self.v2.regs[self.net.state_ids[v, j]]] = x


def compare(ref, net, fnx, seed, ticks, resets, scatter, lowered=False, other=None):
    """[(tick, kind, name, ours, theirs)]. `other` is a second translation (net, fnx) where the operations that have no value of their own in the C++ of Verilator
    (Runner.other) give something else: a value on which our two translations do not agree comes from them, and its kind is "undefined".
    """
    r = random.Random(seed); out = []; ref.start()
    data = [(n, s.width) for n, s in ref.inputs if n not in fnx.clocks and n not in ref.clocks]
    ours = Side(ref, net, fnx, lowered); second = Side(ref, *other, lowered) if other else None

    def given(k):
        d = {}
        for n, w in data: d[n] = random_value(r, w) if n not in resets else ref.now[n] ^ int(k > 0 and r.random() < 0.05)   # a reset changes rarely
        return d

    def outputs(k, x):
        a, b, theirs = ours.outputs(x), second.outputs(x) if second else None, ref.read_outputs()
        for n, v in a.items():
            if v != theirs[n]: out.append((k, "output" if not b or b[n] == v else "undefined", n, v, theirs[n]))
    if not fnx.regs and not fnx.mems:
        for k in range(ticks): x = given(k); ref.send(**x); outputs(k, x)
        return out
    used = {x for x, _ in fnx.dom_reg.values()} | {x for l in fnx.dom_memw.values() for x, _ in l}; last = -1; i = ours.v2.i

    def check(k):
        """compares the state, then gives Verilator's to the translations"""
        for v, words in zip(ref.state, ref.read_state()):
            for j, x in enumerate(words):
                mine = ours.value(v, j); b = second.value(v, j) if second else None
                if mine != x and (k >= 0 or v not in net.unset):   # before the first tick some variables have no value yet
                    name = f"{net.names[v]}[{j}]" if len(words) > 1 else net.names[v]
                    out.append((k, "undefined" if b not in (None, mine) else "memory" if v in net.memory_ids else "register", name, mine, x))
                if mine != x: ours.put(v, j, x)
                if b not in (None, x): second.put(v, j, x)
    check(-1)
    if not used & {n + e for n in ref.clocks for e in ("", "~")}: return out
    for k in range(ticks):
        t = i.tick_reale()
        for u in range(last + 1, t):
            if edges(ref.clocks, u) & used: out.append((k, "clock", f"tick {u}", 0, 1)); return out
            ref.send(**{n: level(p, f, u) for n, (p, f) in ref.clocks.items()})
        if scatter and k:
            s = []
            for v, (_, _, words, w), old in zip(ref.state, ref.layout.fields, ref.read_state()):   # a register held by its asynchronous reset has only one value
                held = lambda j: (v, j) in net.asynchronous and ref.now[net.asynchronous[v, j][0]] == net.asynchronous[v, j][1]   # noqa: E731, B023
                s.append(old if r.random() < 0.2 else [x if held(j) else random_value(r, w) for j, x in enumerate(old)])
            ref.write_state(s); mark = len(out); check(k); del out[mark:]
        x = given(k); ref.send(**x); outputs(k, x)
        i.fronte()
        if second: second.v2.i.fronte()
        ref.send(**{n: level(p, f, t) for n, (p, f) in ref.clocks.items()}); last = t
        check(k)
    return out
