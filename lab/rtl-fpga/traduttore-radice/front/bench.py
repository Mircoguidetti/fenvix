"""The judge: the original files compiled by Verilator, not changed, and the FNX-IR run by the interpreter of the project, side by side.
At every active tick all the outputs (before the clock edge) and all the registers and memories (after it) are compared, bit by bit; a value that differs is
listed and then set to Verilator's, so that one error does not hide another. In half of the runs the registers start every tick from random values: the
circuit is compared also in states that random inputs would never reach.
Some bits have no value of their own in the C++ of Verilator (Runner.junk). A second translation has an extra input, "junk~N", in the place of each of them: a bit
that differs from Verilator is excused only if it changes when, from the same state and with the same inputs, only those extra inputs change."""
import array
import collections
import ctypes
import glob
import hashlib
import itertools
import math
import os
import random
import re
import signal
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "n5-clock", "fnxir2"))
import abbassa  # noqa: E402
import interprete as interpreter1  # noqa: E402
import interprete2 as interpreter2  # noqa: E402
from netlist import ports  # noqa: E402
from tree import NoReference, number  # noqa: E402

LIBRARY = r"""
#include "Vt__pch.h"
%(files)s
// memory that is not all zeros, as in a program that has been working for a while: what Verilator never clears (`noReset`) is seen every time, and is the same every time
void* operator new(std::size_t n) { void* p = std::malloc(n ? n : 1); if (!p) throw std::bad_alloc{}; return std::memset(p, 0xaa, n); }
void* operator new[](std::size_t n) { return operator new(n); }
void* operator new(std::size_t n, std::align_val_t a) { auto k = static_cast<std::size_t>(a); void* p = std::aligned_alloc(k, (n + k - 1) / k * k); if (!p) throw std::bad_alloc{}; return std::memset(p, 0xaa, n); }
void operator delete(void* p) noexcept { std::free(p); }
void operator delete[](void* p) noexcept { std::free(p); }
void operator delete(void* p, std::size_t) noexcept { std::free(p); }
void operator delete[](void* p, std::size_t) noexcept { std::free(p); }
void operator delete(void* p, std::align_val_t) noexcept { std::free(p); }
void operator delete(void* p, std::size_t, std::align_val_t) noexcept { std::free(p); }
namespace {
template <class T> void out(uint32_t*& p, const T& v) { if constexpr (sizeof(T) <= 4) { *p++ = static_cast<uint32_t>(v); } else { *p++ = static_cast<uint32_t>(v); *p++ = static_cast<uint32_t>(v >> 32); } }
template <std::size_t N> void out(uint32_t*& p, const VlWide<N>& v) { for (std::size_t i = 0; i < N; ++i) *p++ = v[i]; }
template <class T, std::size_t N> void out(uint32_t*& p, const VlUnpacked<T, N>& v) { for (std::size_t i = 0; i < N; ++i) out(p, v[i]); }
template <class T> void in(const uint32_t*& p, T& v) { if constexpr (sizeof(T) <= 4) { v = static_cast<T>(*p++); } else { v = p[0] | static_cast<uint64_t>(p[1]) << 32; p += 2; } }
template <std::size_t N> void in(const uint32_t*& p, VlWide<N>& v) { for (std::size_t i = 0; i < N; ++i) v[i] = *p++; }
template <class T, std::size_t N> void in(const uint32_t*& p, VlUnpacked<T, N>& v) { for (std::size_t i = 0; i < N; ++i) in(p, v[i]); }
}
extern "C" {
void* make() { auto* c = new VerilatedContext; c->fatalOnError(false); return new Vt{c, "TOP"}; }
void eval(void* m) { static_cast<Vt*>(m)->eval(); }
void settle(void* m) { auto* r = static_cast<Vt*>(m)->rootp; bool more = Vt___024root___eval_stl(r, 1); for (int i = 0; more && i < 100; ++i) more = Vt___024root___eval_stl(r, 0); }
void inputs(void* m, const uint32_t* p) { auto* r = static_cast<Vt*>(m)->rootp; auto& T = *r->vlSymsp; (void)T; %(inputs)s }
void outputs(void* m, uint32_t* p) { auto& T = *static_cast<Vt*>(m)->rootp->vlSymsp; (void)T; %(outputs)s }
void state(void* m, uint32_t* p) { auto& T = *static_cast<Vt*>(m)->rootp->vlSymsp; (void)T; %(state)s }
void latches(void* m, uint32_t* p) { auto& T = *static_cast<Vt*>(m)->rootp->vlSymsp; (void)T; %(latches)s }
void set_state(void* m, const uint32_t* p) { auto& T = *static_cast<Vt*>(m)->rootp->vlSymsp; (void)T; %(set)s }
}
"""


def run(cmd, **k):
    r = subprocess.run(cmd, capture_output=True, text=True, errors="replace", **k)
    if r.returncode and re.search("memory exhausted|out of memory|Cannot allocate", r.stderr): raise MemoryError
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


LARGE_SOURCE = 4 << 20   # bytes of C++
LARGE = 1024   # elements of a memory that is filled with random values only once
FLAGS = ["-std=c++17", "-fcoroutines", "-O0", "-fPIC", "-fno-gnu-unique", "-ftrivial-auto-var-init=pattern"]   # the last one: a variable of a C++ function that Verilator never clears starts from 0xfe everywhere, not from what the stack has (as `new` in LIBRARY)


def pretty(name):
    """AstNode::prettyName of Verilator"""
    name = name.replace("->", ".")
    name = re.sub(r"__(BRA|KET|DOT|PVT)__", lambda m: {"BRA": "[", "KET": "]", "DOT": ".", "PVT": ""}[m.group(1)], name)
    return re.sub(r"__0([0-9A-Fa-f]{2})", lambda m: chr(int(m.group(1), 16)), name)


def scope_name(name):
    """the same for a scope of the C++, TOP__chip__DOT__a__b: there a dot may also be written __"""
    aside = re.sub(r"__0([0-9A-Fa-f]{2})", lambda m: chr(0xE000 + int(m.group(1), 16)), name)   # characters written as numbers, one of them is _
    return "".join(chr(ord(c) - 0xE000) if 0xE000 <= ord(c) < 0xE100 else c for c in pretty(aside).replace("__", ".")).partition(".")[2]


class Members:
    """where a variable of the tree lives in the C++ model"""

    def __init__(self, folder):
        self.found = {}
        with open(os.path.join(folder, "Vt__Syms.h")) as h: text = h.read()
        self.top = "T.vlInst" if "vlInst.TOP" in text else "T"
        for kind, scope in re.findall(r"^\s+(Vt_\w+)\s+(TOP\w*);", text, re.M):
            inside = "" if scope == "TOP" else scope_name(scope) + "."
            for c, path in self.members(os.path.join(folder, kind + ".h")): self.found.setdefault(inside + pretty(c), []).append(f"{self.top}.{scope}.{path}")

    @staticmethod
    def members(path):
        """[(name, how to reach it)] of the variables of a class; some of them are inside structs"""
        with open(path) as h: lines = h.read().split("\n")
        lines = lines[next((k for k, l in enumerate(lines) if re.match(rf"class .*\b{re.escape(os.path.basename(path)[:-2])} final", l)), 0):]   # before it there are the types of the structs of the circuit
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
        c = self.found.get(name) or self.found.get(re.sub(r"^(__V(?:func|task)_)(.+\.)", r"\2\1", name), [])   # what a function called in a module that is not inlined leaves: the name of the module comes first there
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
        """the values; `dirty` says if some of them had bits past their width (Verilator 5.054 leaves them there after some writes past the end of a register)"""
        data = memoryview(self.buffer).cast("B"); self.dirty = False
        out = [data[4 * at:4 * (at + n * words)].cast("IQ"[n - 1]).tolist() if n < 3 else [int.from_bytes(data[4 * (at + i * n):4 * (at + (i + 1) * n)], "little") for i in range(words)]
               for at, n, words, _ in self.fields]
        for k, (_, _, _, w) in enumerate(self.fields):
            if w % 32 and max(out[k]) >> w: self.dirty = True; out[k] = [x & (1 << w) - 1 for x in out[k]]
        return out

    def put(self, values):
        data = memoryview(self.buffer).cast("B")
        for (at, n, words, _), v in zip(self.fields, values):
            if n < 3: data[4 * at:4 * (at + n * words)] = array.array("IQ"[n - 1], v).tobytes(); continue
            for i in range(words): data[4 * (at + i * n):4 * (at + (i + 1) * n)] = v[i].to_bytes(4 * n, "little")


ENDLESS = 45   # seconds of processor for one evaluation of a model


class Reference:
    def __init__(self, folder, net, fnx, clocks, cache, limits=None):
        self.net = net; self.unseen = False
        tree = net.tree; members = Members(folder)
        self.clocks = clocks; self.inputs = [(n, net.shape(v)) for v, n in net.inputs.items()]; self.outputs = [(n, net.shape(v)) for v, n in net.outputs.items()]
        where = {v: members.place(n, d.get("origName", "")) for v, (n, d) in tree.variables.items()}
        live = {v for v, _ in net.live}; kept = {v for v, _ in net.state_ids} | set(net.memory_ids) | {v for v in net.registers if v not in live and v not in net.memory_ids and v not in net.mixed}   # the last ones always hold their first value
        public = lambda v: tree.variables[v][1].get("isSigPublic")   # noqa: E731   not those that Verilator has added, nor the wires that nobody has declared
        self.state = [v for v in kept if where[v] and (public(v) or v in net.latches)]; self.state.sort(key=lambda v: net.names[v])
        helper = lambda v: net.names[v].split(".")[-1].startswith("__V") and v not in {x for x, _ in net.state_ids}   # noqa: E731   a variable that Verilator adds to swap two values, and that nobody reads later
        self.missing = sorted(net.names[v] for v in {*net.registers, *(net.latches & kept)} if v not in self.state and (public(v) or v in net.latches) and not helper(v))   # registers of the source that nobody compares
        self.unkept = sorted((v for v in {*net.latches, *kept} if v not in self.state and where[v]), key=lambda v: net.names[v])   # read but not compared: latches that the translation does not need as registers, and registers that Verilator has added
        moves = {v for v, ps in net.owners.items() if any(not x.clocks for p in ps for x in p.senses)}   # registers that may change as soon as the state is another one
        self.hidden = any(where[v] is None for v in (net.latches | moves) & kept)   # a value that stays from the time before and that cannot be read: after a state chosen at random nobody knows it
        self.ins, self.outs, self.layout, self.latches = (Layout(x) for x in ([s for _, s in self.inputs], [s for _, s in self.outputs], [net.shape(v) for v in self.state], [net.shape(v) for v in self.unkept]))
        members_of = {n: where[v] for v, n in [*net.inputs.items(), *net.outputs.items()]}
        if None in members_of.values(): raise NoReference("a port is not in the C++ of Verilator")
        files = sorted(glob.glob(os.path.join(folder, "Vt*.cpp"))); files = files if sum(map(os.path.getsize, files)) > LARGE_SOURCE else []   # those of a large circuit are compiled one by one, together
        text = LIBRARY % {"files": "bool Vt___024root___eval_stl(Vt___024root*, CData);" if files else "\n".join(f'#include "{os.path.basename(f)}"' for f in sorted(glob.glob(os.path.join(folder, "Vt*.cpp")))),
                          "inputs": " ".join(f"in(p, {members_of[n]});" for n, _ in self.inputs), "outputs": " ".join(f"out(p, {members_of[n]});" for n, _ in self.outputs),
                          "state": " ".join(f"out(p, {where[v]});" for v in self.state), "latches": " ".join(f"out(p, {where[v]});" for v in self.unkept), "set": " ".join(f"in(p, {where[v]});" for v in self.state)}
        self.registers = {(v, k): net.shape(v).width for v, k in net.live if v in self.state}
        self.numbers, self.limits = written_numbers(net), limits   # limits: solver.Limits, the same one for every model
        self.aims = limits and limits.aims or Aims(net.asked(fnx))
        if limits: limits.aims = self.aims   # looking for them again, for the model of a customer, would take as long
        path = os.path.join(folder, "bench-" + hashlib.sha1(text.encode()).hexdigest()[:10])
        if not os.path.exists(path + ".so"):   # the same circuit with other periods has the same model
            with open(path + ".cpp", "w") as h: h.write(text)
            include, header, lib = runtime(cache); command = ["g++", *FLAGS, "-include", header, f"-I{folder}", *include]; made = [path + ".cpp"]
            if len(files) > 1:
                with ThreadPoolExecutor(2) as pool: list(pool.map(lambda f: run([*command, "-c", f, "-o", f + ".o"]), made := [*made, *files]))
                made = [f + ".o" for f in made]
            run([*command, "-shared", *made, lib, f"-Wl,-rpath,{os.path.dirname(lib)}", "-o", path + ".so"])
        try: self.lib = ctypes.CDLL(path + ".so", mode=ctypes.RTLD_LOCAL)
        except OSError as e: raise NoReference("the C++ of Verilator asks for a function that is not there (`import \"DPI-C\"`): " + str(e).split(": ", 1)[-1][:100]) from None
        self.lib.make.restype = ctypes.c_void_p
        for f in ("eval", "settle", "inputs", "outputs", "state", "latches", "set_state"): getattr(self.lib, f).argtypes = [ctypes.c_void_p] + ([ctypes.c_void_p] if f not in ("eval", "settle") else [])

        self.ones, self.zeros, self.widths, self.cleaned = {}, {}, {**{x: s.width for n, s in self.outputs for x in ports(n, s)}, **self.registers}, 0

    def note(self, n, v): self.ones[n] = self.ones.get(n, 0) | v; self.zeros[n] = self.zeros.get(n, 0) | ~v

    def shows(self, other, names):
        """those of `names` that depend only on states of `other`, another model of the same circuit, in which this model can be put too: only then nothing different here
        says something about a difference there. A value that this model hides does no harm: it can only make more differences"""
        hidden = set(other.state) - set(self.state); touched = self.net.affected(hidden) if hidden else set()
        return {n for n in names if n not in touched and re.sub(r"\[\d+\]$", "", n) not in touched}

    def moved(self):
        """how many bits of outputs and registers have been both 0 and 1 while they were compared, on how many (memories are not counted)"""
        return sum((self.ones[n] & self.zeros[n] & (1 << self.widths[n]) - 1).bit_count() for n in self.ones), sum(self.widths[n] for n in self.ones)

    def start(self):
        self.model = self.lib.make(); self.now = {x: 0 for n, s in self.inputs for x in ports(n, s)}; self.send()

    def send(self, **values):
        self.now.update(values); self.ins.put([[self.now[x] for x in ports(n, s)] for n, s in self.inputs]); self.lib.inputs(self.model, self.ins.buffer); self.run("eval")

    def run(self, *what):
        """some models of Verilator have a loop that never ends: SIGVTALRM stops the whole process, and check.once says so"""
        signal.setitimer(signal.ITIMER_VIRTUAL, ENDLESS)
        for f in what: getattr(self.lib, f)(self.model)
        signal.setitimer(signal.ITIMER_VIRTUAL, 0)

    def read_outputs(self): self.lib.outputs(self.model, self.outs.buffer); return {x: v for (n, s), words in zip(self.outputs, self.outs.get()) for x, v in zip(ports(n, s), words)}

    def read_state(self):
        """{variable: [value of every element]}. Bits past the width of a register would spoil what Verilator works out later: it gets the same values without them"""
        self.lib.state(self.model, self.layout.buffer); out = dict(zip(self.state, self.layout.get()))
        if not self.layout.dirty: return out
        self.cleaned += 1; self.write_state(out); self.lib.state(self.model, self.layout.buffer); return dict(zip(self.state, self.layout.get()))

    def read_latches(self): self.lib.latches(self.model, self.latches.buffer); return dict(zip(self.unkept, self.latches.get()))

    def write_state(self, values):
        """puts values in the registers, then lets the circuit follow them: the wires, and what starts because a clock or a reset made inside has changed"""
        self.layout.put([values[v] for v in self.state]); self.lib.set_state(self.model, self.layout.buffer); self.run("settle", "eval")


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
    if k < 0.85: n, x, all_ = r.randrange(w), r.getrandbits(w), (1 << w) - 1; return r.choice((1 << n, x >> n << n, x >> n, all_ ^ 1 << n, (1 << n) - 1, x >> n << n | 1 << n))   # one bit alone, or nothing above it, or below: a priority encoder has a result for each place
    return (r.choice((0, 0, 0, 1 << w, 1 << w, 1 << w - 1)) + r.choice((0, 0, 0, 1, -1, 2, -2))) & (1 << w) - 1


COMPARISONS = {"eq", "ne", "ult", "ule", "slt", "sle", "ugt", "uge", "sgt", "sge"}


class Aims:
    """what is worth trying in a circuit. Chosen at random, a state of 8 bits with one bit on, or an instruction, would almost never come up. It only chooses what is tried: the values that come out are
    always compared with Verilator.  alone: {leaf: [(mask, bits)]}, the values that the circuit compares each leaf with; scenes: [{leaf: (mask, bits)}], what all the leaves have to be together for a
    comparison to be at its limit, or for the choices that lead to a place in the circuit to be made all together. A leaf is the name of an input, the number of a register, or ("mem", number) for the
    words of a memory"""

    STEPS = 1000   # for one question: the same node may be behind another one in very many ways
    CONE = 300     # nodes that `forward` works out for one value

    def __init__(self, fnx, limit=20000, steps=1_000_000):
        """limit: how many scenes, and how many sides of a choice; steps: how many nodes are looked at in all, a part of them for each kind of question, so that none is left without"""
        self.fnx, self.limit, self.left, self.sides, self.salt, self.cones, self.systems, self.orders = fnx, limit, 0, collections.deque(), 0, {}, {}, {}; self.leaves = {**{i: n for i, n, _ in fnx.ingressi}, **{i: i for i in fnx.regs}}; self.order = {i: k for k, i in enumerate(fnx.nodi)}
        self.seen, self.scenes, self.out = set(), [], collections.defaultdict(set); asked = [i for i, (op, _, _, _) in fnx.nodi.items() if op in COMPARISONS]
        for n, i in enumerate(asked): self.steps = steps * 4 // 10 // len(asked) if len(asked) * self.STEPS * 10 > steps * 4 else 10 * self.STEPS; self.limits(n, i)
        self.steps = steps * 3 // 10; self.solve(); self.follow(); self.steps = steps * 3 // 10
        while self.sides and self.steps > 0: self.keep(*self.sides.popleft())
        self.alone = {leaf: sorted(x) for leaf, x in self.out.items()}

    def constant(self, i): return self.fnx.nodi[i][3][0] if i in self.fnx.nodi and self.fnx.nodi[i][0] == "const" else None

    def limits(self, n, i):
        """a comparison at its limit, and on both sides of it"""
        op, _, args, _ = self.fnx.nodi[i]; w = self.fnx.larghezze[args[0]]; all_ = (1 << w) - 1; near = (0,) if op in ("eq", "ne") else (0, 1, -1)
        for a, b in (args, args[::-1]):
            if (x := self.constant(a)) is not None and self.constant(b) is None:
                for d in near: self.together(b, w, x + d & all_)
        if self.constant(args[0]) is not None or self.constant(args[1]) is not None or w < 5: return
        easy, met, kept = self.easy(args), False, self.steps // 4; self.steps -= kept   # kept: for the last tries
        for k in range(2):   # two things that change: by chance they would never be equal. One is worth what comes, and the other follows. `count == width * height - 1`
            for d in near:
                for side, again in itertools.product(easy[::-1 if k else 1], range(6)):   # again: the other side may be worth only some numbers (`10 * n`)
                    found = {}; x = self.worth(args[side], found, random.Random(f"{n} {k} {side} {again}" if again else f"{n} {k} {side}"))
                    if x is None: x = random.Random(f"{n} {k}").getrandbits(w); self.ask((args[side], 0, w, x), found=found)
                    if self.together(args[1 - side], w, x + d & all_, found): met |= not d; break
        self.steps = max(self.steps, 0) + kept
        for value in (0, all_) if not met else ():   # they may be equal only at the ends (`a & 32'hffff_f000` and `c * d - 1`)
            met = met or self.ask((args[easy[1]], 0, w, value), found=(found := {})) and self.together(args[easy[0]], w, value, found)
        for fill in (0, -1) if not met and None not in map(self.cone, args) else ():   # or where the leaves are all 0, or all 1 (`a & 32'hffff_f000` and `$countones(b)`)
            found = {self.leaf(x): ((m := (1 << self.fnx.larghezze[x]) - 1), fill & m) for a in args for x in self.cone(a)[1]}
            if len({self.worth(a, found, random.Random(0)) for a in args}) == 1 and len(self.scenes) < self.limit: self.scenes.append(found)

    def together(self, i, w, value, given=None):
        """tries to make node i worth `value`, with what is `given` already. True if it is so"""
        for self.salt in range(4):
            found = dict(given or {}); good = self.ask((i, 0, w, value), found=found); sure = good and found and self.worth(i, dict(found), random.Random(f"{i} {self.salt}")) == value
            if sure or self.cone(i) is None: break
        self.salt = 0
        if not sure and (near := self.climb(i, value, given or {})): found, sure, good = near, True, True
        for leaf, x in found.items() if good or not given else (): self.out[leaf].add(x)
        if good and len(found) > 1 and len(self.scenes) < self.limit: self.scenes.append(found)
        return sure

    def climb(self, i, value, given, tries=200):
        """for what `aim` does not reach (`$countones(a) == 20`): the leaves start at random, one bit at a time changes, and stays so when node i comes nearer to `value`. The leaves that make it so, None if it stops before"""
        if self.cone(i) is None or self.steps <= 0: return None
        chance = random.Random(f"{i} {value} climb"); found = dict(given); x = self.worth(i, found, chance); far = abs(x - value)
        free = [(leaf, k) for y in self.cone(i)[1] for leaf in (self.leaf(y),) for k in range(self.fnx.larghezze[y]) if not given.get(leaf, (0, 0))[0] >> k & 1]; chance.shuffle(free); still = 0
        for (leaf, k), _ in zip(itertools.cycle(free), range(tries)):
            if not far or still > len(free) or self.steps <= 0: break
            trial = {**found, leaf: (found[leaf][0], found[leaf][1] ^ 1 << k)}; x = abs(self.worth(i, trial, chance) - value); still += 1
            if x < far: found, far, still = trial, x, 0
        return found if not far else None

    def keep(self, *what):
        found = {}; self.ask(what, found=found)
        for leaf, x in found.items(): self.out[leaf].add(x)

    def ask(self, *whats, found):
        """`aim` for each of `whats`, as long as they go together"""
        self.left = before = max(0, min(self.STEPS, self.steps)); good = all(self.aim(*x, found) for x in whats); self.steps -= before - max(self.left, 0); return good

    def leaf(self, i): return self.leaves[i] if i in self.leaves else ("mem", self.fnx.nodi[i][2][0])

    def cone(self, i):
        """(the nodes that make node i, in order; its leaves), None if they are too many"""
        if i not in self.cones:
            nodes, leaves, todo = set(), set(), [i]
            while todo and len(nodes) <= self.CONE:
                x = todo.pop()
                if x in self.leaves or self.fnx.nodi[x][0] == "memr": leaves.add(x)
                elif x not in nodes: nodes.add(x); todo += self.fnx.nodi[x][2]
            self.cones[i] = None if todo else (sorted(nodes, key=self.order.__getitem__), sorted(leaves))
        return self.cones[i]

    def forward(self, i, found, chance):
        """what node i is worth when the bits of its leaves that `found` does not fix are chosen at random; `found` has them all then. None if that is too long"""
        from ops import OPS
        if self.cone(i) is None: return None
        nodes, leaves = self.cone(i); fnx, v = self.fnx, {}; self.left -= len(nodes)
        for x in leaves:
            all_, leaf = (1 << fnx.larghezze[x]) - 1, self.leaf(x); mask, bits = found.get(leaf, (0, 0)); v[x] = bits | chance.getrandbits(fnx.larghezze[x]) & all_ & ~mask; found[leaf] = all_ | mask, v[x]
        for x in nodes: op, w, args, numbers = fnx.nodi[x]; v[x] = OPS[op][2](w, [fnx.larghezze[a] for a in args], [v[a] for a in args], numbers)
        return v[i]

    def worth(self, *what):
        """`forward`, outside of a question"""
        self.left = 0; x = self.forward(*what); self.steps += self.left; return x

    def aim(self, i, low, w, value, found):
        """puts in `found` what the leaves need for the w bits of node i from `low` on to be `value`; each side of a mux is a choice of its own. False if two needs are one against the other"""
        fnx, constant, all_ = self.fnx, self.constant, (1 << w) - 1; self.left -= 1
        if self.left < 0: return True   # too far
        op, _, args, numbers = fnx.nodi.get(i, (None, 0, (), ()))
        if i in self.leaves or op == "memr":
            leaf = self.leaf(i); mask, bits = found.get(leaf, (0, 0)); here = all_ << low
            if value >> w: return False   # an input never has more bits than its port
            if (bits ^ value << low) & mask & here: return False
            found[leaf] = mask | here, bits | value << low; return True
        if op == "const": return (numbers[0] >> low & all_) == value
        if op == "extract": return self.aim(args[0], low + numbers[0], w, value, found)
        if op == "concat":
            at, good = 0, True
            for a in reversed(args):
                n = fnx.larghezze[a]; first, last = max(low, at), min(low + w, at + n)
                if first < last: good &= self.aim(a, first - at, last - first, value >> first - low & (1 << last - first) - 1, found)
                at += n
            return good
        if op == "repl":   # the same piece again and again: the sign of a number made wider
            n = fnx.larghezze[args[0]]; x = [(value >> max(at - low, 0) & (1 << min(at + n, low + w) - max(at, low)) - 1, max(low - at, 0), min(at + n, low + w) - max(at, low)) for at in range(low - low % n, low + w, n)]
            return all([self.aim(args[0], start, size, bits, found) for bits, start, size in dict.fromkeys(x)])
        if op in ("and", "or", "xor", "add", "sub") and (a := constant(args[1])) is not None or op in ("and", "or", "xor", "add") and (a := constant(args[0])) is not None:   # `(adr & 32'hffff0000) == BASE`, `adr - BASE < SIZE`
            x = args[0] if constant(args[1]) is not None else args[1]; k = a >> low
            if op in ("add", "sub"): return low == 0 and self.aim(x, 0, w, (value - k if op == "add" else value + k) & all_, found)
            if op == "xor": return self.aim(x, low, w, (value ^ k) & all_, found)
            if (value & ~k if op == "and" else k & ~value) & all_: return False
            free, at, good = (k if op == "and" else ~k) & all_, 0, True   # the other bits may be anything
            while free >> at:
                while not free >> at & 1: at += 1
                n = 1
                while free >> at + n & 1: n += 1
                good &= self.aim(x, low + at, n, value >> at & (1 << n) - 1, found); at += n
            return good
        if op == "sub" and (a := constant(args[0])) is not None: return low == 0 and self.aim(args[1], 0, w, a - value & all_, found)
        if op == "not": return self.aim(args[0], low, w, ~value & all_, found)
        chance = random.Random(f"{i} {low} {value} {self.salt}")   # the same choice every time
        if op in ("add", "sub", "mul") and not low or op == "xor":   # two things that change: one is worth what comes, and the other follows. `adr + len > top`
            if self.follows(op, args, low, w, value, chance, found): return True
            if op == "xor" and not low and w == fnx.larghezze[i] and self.alike(i, value, chance, found): return True
            if op != "mul": x = chance.getrandbits(w); return self.aim(args[0], low, w, x, found) and self.aim(args[1], low, w, (value - x if op == "add" else x - value if op == "sub" else x ^ value) & all_, found)
        if op in ("mul", "divu", "divs", "modu", "mods") and not low and w == fnx.larghezze[i]: return self.divided(op, args, w, value, chance, found)
        if op in ("and", "or") and w == 1:   # both of them, or the one that is enough
            if value == (op == "and"): return all([self.aim(a, low, 1, value, found) for a in args])
            return self.aim(chance.choice(args), low, 1, value, found)
        if op in ("and", "or"):   # what one of them does not decide, the other does
            x, y = chance.getrandbits(w), chance.getrandbits(w); x, y = (x | value, y & ~x | value) if op == "and" else (x & value, (y | ~x) & value)
            return self.aim(args[0], low, w, x, found) and self.aim(args[1], low, w, y & all_, found)
        if op in ("shl", "shru") and constant(args[1]) is None and not low and w == fnx.larghezze[i]:
            wide = fnx.larghezze[args[1]]; most = min((value & -value).bit_length() - 1 if op == "shl" and value else w - value.bit_length(), w - 1, (1 << wide) - 1); n = chance.randint(0, most)
            return self.aim(args[1], 0, wide, n, found) and self.aim(args[0], 0 if op == "shl" else n, w - n, value >> n if op == "shl" else value, found)
        if op in COMPARISONS: return self.compare(op, args, value, chance, found)
        if op == "mux" and (i, low, w, value) not in self.seen and len(self.seen) < self.limit:
            self.seen.add((i, low, w, value))
            self.sides += [(a, low, w, value) for a in args[1:]]
        if op == "mux":
            k = chance.randrange(2); good = [constant(a) is None or constant(a) >> low & all_ == value for a in args[1:]]   # the side that may be worth it
            if not good[k]: k = 1 - k
            return good[k] and self.aim(args[1 + k], low, w, value, found) and self.aim(args[0], 0, 1, 1 - k, found)   # what it chooses first: `a < b ? a : b`
        return True   # nobody knows here: as it comes

    def easy(self, args): return sorted((0, 1), key=lambda k: -len(self.cone(args[k])[0]) if self.cone(args[k]) else 1)   # first the side that is made of more: a leaf, or something simple, can follow whatever comes

    def follows(self, op, args, low, w, value, chance, found):
        """two things that change in a sum, a difference, a product: True if one can be worth what comes and the other what is missing"""
        all_ = (1 << w) - 1
        for k in self.easy(args):
            trial = dict(found); x = self.forward(args[k], trial, chance)
            if x is None or self.left < 0: continue
            x = x >> low & all_
            if op == "mul":
                if not x & 1 or self.constant(args[1 - k]) is not None: continue
                y = value * pow(x, -1, 1 << w)
            else: y = value - x if op == "add" else x ^ value if op == "xor" else x - value if k == 0 else value + x
            if self.aim(args[1 - k], low, w, y & all_, trial): found.update(trial); return True
        return False

    def divided(self, op, args, w, value, chance, found):
        """`a * b == K`, `a / b == K`, `a % b == K`, for numbers without sign: a few pairs of factors, or a divisor and what it divides"""
        a, b = map(self.constant, args); top = 1 << w - (op in ("divs", "mods")); pairs = []
        if value >= top: return False
        if op == "mul":
            if a is not None: args, a, b = args[::-1], b, a
            some_ = [b] if b is not None else [x for x in (*range(1, 200), *(1 << k for k in range(8, w)), *(chance.randrange(top) for _ in range(20))) if 0 < x < top and value % x == 0]; chance.shuffle(some_)
            pairs = [(value // y, y) for y in some_[:6] if y and value % y == 0]
            if b: n = (b & -b).bit_length() - 1; pairs += [((value >> n) * pow(b >> n, -1, 1 << w) & (1 << w - n) - 1, b)] if value % (1 << n) == 0 else []   # as the product goes past the end
        else:
            rest = op[:3] == "mod"; most = top - 1 if rest else (top - 1) // max(value, 1)
            for y in [b] if b is not None else [chance.randint(1, max(1, min(most, 1 << k))) for k in (3, 7, w)]:
                if not y or rest and y <= value or not rest and value * y >= top: continue
                x = value + y * chance.randint(0, (top - 1 - value) // y) if rest else min(value * y + chance.randrange(y), top - 1)
                if a is None or (a % y if rest else a // y) == value: pairs.append((x if a is None else a, y))
        for x, y in pairs:
            trial = dict(found)
            if self.aim(args[0], 0, w, x, trial) and self.aim(args[1], 0, w, y, trial): found.update(trial); return True
        return False

    def compare(self, op, args, value, chance, found):
        """the same for a comparison that has to be true, or false"""
        w = self.fnx.larghezze[args[0]]; all_ = (1 << w) - 1
        if op in ("eq", "ne") and (op == "eq") != bool(value): return True   # different: it is almost always so
        x, y = (self.constant(a) for a in args)
        if x is None and y is None:
            for k in self.easy(args):   # one is worth what comes
                trial = dict(found); known = self.forward(args[k], trial, chance)
                if known is not None and self.beside(op, args, *((known, None) if k == 0 else (None, known)), value, chance, trial): found.update(trial); return True
            k = chance.getrandbits(w); return self.aim(args[1], 0, w, k, found) and self.beside(op, args, None, k, value, chance, found)
        return self.beside(op, args, x, y, value, chance, found)

    def beside(self, op, args, x, y, value, chance, found):
        """the same when one side, x or y, is known"""
        w = self.fnx.larghezze[args[0]]; k = x if x is not None else y
        if op not in ("eq", "ne"):   # on the side where it is so, near the limit half of the times
            signed = 1 << w - 1 if op[0] == "s" else 0; less = (op[1:] in ("lt", "le")) == bool(value); equal = (op[2] == "e") == bool(value); k ^= signed
            if x is not None: less = not less   # K < b
            low, high = (0, k if equal else k - 1) if less else (k if equal else k + 1, (1 << w) - 1)
            if low > high: return False
            k = ((high if less else low) if chance.random() < 0.5 else chance.randint(low, high)) ^ signed
        return self.aim(args[1 if x is not None else 0], 0, w, k, found)

    @staticmethod
    def system(f, bits, chance):
        """f, of a number of so many bits, as a sum without carries of what each bit gives: (f(0), {highest bit: (what it changes, the bits that do it)}, [the bits that together change nothing]); None if it is something else"""
        tries = [[chance.getrandbits(bits) for _ in range(3)] for _ in range(8)]
        if any(f(a) ^ f(b) ^ f(c) != f(a ^ b ^ c) for a, b, c in tries): return None
        base = f(0); rows, free = {}, []
        for k in range(bits):
            x, made = f(1 << k) ^ base, 1 << k
            while x and x.bit_length() in rows: y, by = rows[x.bit_length()]; x ^= y; made ^= by
            if x: rows[x.bit_length()] = x, made
            else: free.append(made)
        return base, rows, free

    @staticmethod
    def solution(system, value, chance):
        """a number where the function of `system` is worth `value`, None if there is none"""
        base, rows, free = system; x = base ^ value; made = 0
        for y in free: made ^= y if chance.random() < 0.5 else 0
        while x and x.bit_length() in rows: y, by = rows[x.bit_length()]; x ^= y; made ^= by
        return None if x else made

    def alike(self, i, value, chance, found):
        """node i is a sum without carries of two things made of the same leaf (`n ^ (n >> 1)`, a Gray code): True if there is a value of the leaf for this one"""
        nodes, leaves = self.cone(i) or ((), ()); wide = self.fnx.larghezze
        if len(leaves) != 1 or wide[leaves[0]] > 64 or wide[leaves[0]] < wide[i]: return False
        if i not in self.systems:
            left = self.left; self.systems[i] = self.system(lambda n: self.forward(i, {self.leaf(leaves[0]): ((1 << wide[leaves[0]]) - 1, n)}, chance), wide[leaves[0]], chance)
            self.steps -= left - self.left; self.left = left   # once for each node: it is not a part of this question
        n = self.solution(self.systems[i], value, chance) if self.systems[i] else None
        return n is not None and self.aim(leaves[0], 0, wide[leaves[0]], n, found)

    def solve(self, cost=600_000):
        """for the equalities that `aim` does not reach, when they are sums without carries of the bits of the leaves, as the remainder of a CRC: a system of equations. cost: how many operations it may take in all"""
        from ops import OPS
        fnx, order = self.fnx, self.order
        for i, (op, _, args, _) in sorted(fnx.nodi.items(), key=lambda x: x[1][0] not in ("eq", "ne")):   # the others, where the two sides are equal, if there is still time
            if op not in COMPARISONS or fnx.larghezze[args[0]] < 5: continue
            cone, leaves, todo = set(), set(), [*args]
            while todo and len(cone) < 3000:
                x = todo.pop()
                if x in cone or x in leaves: continue
                if x in self.leaves or fnx.nodi[x][0] == "memr": leaves.add(x); continue
                cone.add(x); todo += fnx.nodi[x][2]
            order_ = sorted(cone, key=order.__getitem__); places, bits = {}, 0
            for x in sorted(leaves, key=str): places[x] = bits; bits += fnx.larghezze[x]
            if todo or not 0 < bits <= 256 or not any(fnx.nodi[x][0] == "xor" for x in cone): continue

            def differ(n):
                """the bits where the two sides are not equal, with n in the leaves"""
                v = {x: n >> at & (1 << fnx.larghezze[x]) - 1 for x, at in places.items()}
                for x in order_: o, w, a, k = fnx.nodi[x]; v[x] = OPS[o][2](w, [fnx.larghezze[y] for y in a], [v[y] for y in a], k)
                return v[args[0]] ^ v[args[1]]
            cost -= (bits + 40) * len(cone); chance = random.Random(f"{i}")
            if cost < 0: return
            if not (system := self.system(differ, bits, chance)): continue
            for _ in range(4):
                if (made := self.solution(system, 0, chance)) is None: break   # they are never equal
                found = {}
                for y, at in places.items(): w = fnx.larghezze[y]; found[self.leaves.get(y) if y in self.leaves else ("mem", fnx.nodi[y][2][0])] = (1 << w) - 1, made >> at & (1 << w) - 1
                self.scenes.append(found)

    def follow(self):
        """from what the circuit gives back towards what it is made of: the choices that lead to each place, all together. `if (op == ALU) case (f3) ...` needs both, and by chance they would never come together"""
        fnx = self.fnx; roots = [i for _, i in fnx.uscite] + [d["next"] for d in fnx.regs.values()]; todo = collections.deque((i, {}) for i in roots); seen = set()
        for d in fnx.mems.values():
            for on, at, x in d["scritture"]:
                here = {}
                if self.ask((on, 0, 1, 1), found=here) and here: self.scenes.append(here)
                todo += [(on, {}), (at, here), (x, here)]
        while todo and len(self.scenes) < self.limit:
            i, here = todo.popleft()
            if i in seen or i not in fnx.nodi: continue
            seen.add(i); op, w, args, _ = fnx.nodi[i]
            if op == "mux" or op in ("and", "or") and w == 1:
                sides = [(args[0], 1, args[1]), (args[0], 0, args[2])] if op == "mux" else [(args[0], int(op == "and"), args[1]), (args[1], int(op == "and"), args[0])]
                for on, value, a in sides:
                    more = dict(here)
                    if not self.ask((on, 0, 1, value), found=more) or len(more) > 24: more = {}; self.ask((on, 0, 1, value), found=more)
                    if more and more != here: self.scenes.append(more)
                    todo.append((a, more))
                if op == "mux": todo.append((args[0], here))
            else:
                if op in COMPARISONS and self.ask((i, 0, 1, 1), found=(more := dict(here))) and more != here: self.scenes.append(more)   # what is under it may be the same thing on both sides of a choice that we have lost
                todo += [(a, here) for a in args]

    def scene(self, seed, tick):
        """{leaf: (mask, bits)}: nothing, or some of the scenes that can be together. Each tick has the next ones of an order that depends on the seed: in a large circuit those that matter are few, and by chance they would not come up"""
        out, n = {}, len(self.scenes)
        if not n: return out
        if seed not in self.orders: self.orders[seed] = random.Random(f"{seed} order").sample(range(n), n), next(x for x in itertools.count(24) if math.gcd(x, n) == 1)
        order, step = self.orders[seed]
        for k in range(random.Random(f"{seed} {tick} scene").choice(((1, 2, 3, 8, 24, 24), (1, 1, 2, 3), (0,))[tick % 3])):   # the third time nothing: most inputs stay as they are
            more = self.scenes[order[(tick * step + k) % n]]
            if not any((out[x][1] ^ bits) & out[x][0] & mask for x, (mask, bits) in more.items() if x in out): out.update({x: (mask | out.get(x, (0, 0))[0], bits | out.get(x, (0, 0))[1]) for x, (mask, bits) in more.items()})
        return out


def written_numbers(net):
    """({width: the numbers of that width in the tree that Verilator has written}, {width: the places where a piece of that width starts}): the aims come from our own translation, and a comparison that
    it has lost would not be there"""
    out, places = collections.defaultdict(set), collections.defaultdict(set)
    for n in net.tree.at.values():
        if n["type"] not in ("CONST", "SEL") or not (s := net.tree.shape(n.get("dtypep"))) or s.dims or s.width < 3: continue
        if n["type"] == "SEL" and (x := number(n["lsbp"][0])) is not None: places[s.width].add(x)   # `adr[31:12] == PAGE`
        elif n["type"] == "CONST" and (x := number(n)) is not None: out[s.width].add(x & (1 << s.width) - 1)
    numbers = {w: x for w, xs in out.items() if (x := sorted(xs - {0, (1 << w) - 1}))}; return numbers, {w: sorted(x) for w, x in places.items() if w in numbers}


def chosen_value(r, w, aims, numbers=None, scene=None):
    """random_value, half of the times with the bits of some of the aims. numbers: as written_numbers says; scene: the (mask, bits) that this leaf has now in Aims.scene"""
    x = random_value(r, w)
    if numbers and r.random() < 0.2:
        whole, places = numbers; pieces = [n for n in places if n < w]
        if w in whole and (not pieces or r.random() < 0.5): x = r.choice(whole[w])
        elif pieces: n = r.choice(pieces); at = r.choice(places[n]); x = x & ~((1 << n) - 1 << at) | r.choice(whole[n]) << at if at + n <= w else x
    if aims and r.random() < 0.5:
        used = 0
        for mask, bits in (r.choice(aims) for _ in range(r.choice((1, 1, 2, 4)))):
            if not mask & used: x = x & ~mask | bits; used |= mask
    return x & ~scene[0] | scene[1] if scene else x


SAMPLES = 64   # values tried in the extra inputs to see which bits they change
TWINS = 24


def some(r, w, inputs=()):
    """a value for an extra input. Often one bit alone: 1 << 40 is 1 << 8 in the C++ of an x86. Sometimes the one of an input, because nobody finds by chance the only value for which `a == junk`"""
    if inputs and r.random() < .3: return r.choice(sorted(inputs)) & (1 << w) - 1
    return random_value(r, w) if r.random() < .6 else 1 << r.randrange(w) if r.random() < .8 else 0


class Side:
    """one translation while it runs"""

    def __init__(self, ref, net, fnx, lowered):
        self.ref, self.net, self.fnx, self.seen, self.refused = ref, net, fnx, {}, 0
        self.v2 = Version2(fnx, lowered) if fnx.regs or fnx.mems else None; self.junk = [(n, w) for _, n, w in fnx.ingressi if n.startswith("junk~")]
        if self.v2: self.settle()

    def outputs(self, inputs):
        if self.v2: self.v2.i.imposta(inputs); return self.v2.i.valuta()
        return combinational(self.fnx, {**{n: 0 for n in self.ref.clocks}, **inputs})

    def settle(self):
        """what the registers are worth at the end of a tick, for those that clocks and resets made inside the circuit are still about to change"""
        if self.net.views or self.net.late_writes: self.seen = self.v2.i.valuta()

    def value(self, v, k):
        """register or element of memory; None if this translation does not have it"""
        if v in self.net.memory_ids: return self.values(v, self.net.shape(v).words())[k]
        if (v, k) in self.net.views: return self.seen[self.net.views[v, k]]
        i = self.net.state_ids.get((v, k))
        if i is None: return None if (v, k) in self.net.live or v not in self.net.registers or v in self.net.tree.halves else self.net.initial_value(v, k)   # an element that no process writes is a constant
        return self.v2.inner.R[self.v2.regs[i]]

    def values(self, v, n):
        """all the n elements of a variable; for a memory, also the writes that a clock made inside is still about to do"""
        if v not in self.net.memory_ids: return [self.value(v, k) for k in range(n)]
        out = self.v2.inner.M[self.v2.mems[self.net.memory_ids[v]]]; late = [[self.seen[x] for x in w] for w in self.net.late_writes.get(v, ())]
        if any(on for on, _, _ in late):
            out = list(out)
            for on, a, x in late:
                if on and a < n: out[a] = x
        return out

    # ---------- the extra inputs of a translation made with Runner.junk
    def save(self):
        if not self.v2: return None
        i, clock = self.v2.inner, self.v2.i; return dict(i.R), {m: list(w) for m, w in i.M.items()}, {n: getattr(clock, n) for n in ("t", "k") if hasattr(clock, n)}

    def load(self, saved):
        i, clock = self.v2.inner, self.v2.i; i.R = dict(saved[0]); i.M = {m: list(w) for m, w in saved[1].items()}
        for n, x in saved[2].items(): setattr(clock, n, x)
        clock.imposta({}); self.settle()

    def step(self, inputs):
        """the outputs, then the state goes one tick on"""
        out = self.outputs(inputs)
        if self.v2: self.v2.i.fronte(); self.settle()
        return out

    def changing(self, saved, inputs, found, r):
        """{where: bits that change with the extra inputs}, for the differences found at a tick that starts from `saved`; it leaves the state as it was"""
        first, out = {where: a for _, _, where, a, _ in found}, {where: 0 for _, _, where, _, _ in found}   # first: ours, that has the value of the standard in the place of the extra inputs
        for k in range(SAMPLES + max(w for _, w in self.junk) if self.junk else 0):   # at the end every bit alone, one after the other
            values = self.step({**inputs, **{n: some(r, w, {*inputs.values()}) if k < SAMPLES else 1 << (k - SAMPLES) % w for n, w in self.junk}}); now = {w: values[w] if kind == "output" else self.value(*w) for kind, _, w, _, _ in found}
            if self.v2: self.load(saved)
            for w, x in now.items(): out[w] |= (x or 0) ^ (first[w] or 0)
            if not any((a ^ b) & ~out[w] for _, _, w, a, b in found): break
        for kind, _, w, a, b in found:
            if (a ^ b) & ~out[w] and self.junk and self.refused < 8:   # after some that are really different there is nothing left to excuse
                if self.can_be(saved, inputs, kind, w, b, r): out[w] = -1   # an overflow of 8 bits out of 256 values: the samples may never meet it
                else: self.refused += 1
        return out

    def can_be(self, saved, inputs, kind, where, wanted, r):
        """does some value of the extra inputs give `wanted`, that Verilator has, to this output or register? The solver looks for it, with the registers and the other inputs as they are. False when it is not known"""
        from ops import OPS
        fnx, extra = self.fnx, {i: w for i, n, w in self.fnx.ingressi if n.startswith("junk~")}; node = dict(fnx.uscite).get(where) if kind == "output" else fnx.regs[self.net.state_ids[where]]["next"] if where in self.net.state_ids else None
        if node is None or node not in fnx.nodi: return False
        old = {k: saved[0][i] for k, i in self.v2.regs.items()} if saved else {}; memories = {k: saved[1][i] for k, i in self.v2.mems.items()} if saved else {}

        def whole(values):
            v = {i: values.get(n, 0) for i, n, _ in fnx.ingressi} | old
            for i, (op, w, args, numbers) in fnx.nodi.items():
                if op == "memr": v[i] = memories[args[0]][v[args[1]]] if v[args[1]] < len(memories[args[0]]) else 0
                else: v[i] = OPS[op][2](w, [fnx.larghezze[a] for a in args], [v[a] for a in args], numbers)
            return v
        moved = kind == "output"
        for _ in range(4):   # is this node what the circuit gives? A register may not be written at this edge
            values = {**inputs, **{n: r.getrandbits(w) for n, w in self.junk}}; v = whole(values); seen = self.step(values); now = seen[where] if kind == "output" else self.value(*where)
            if saved: self.load(saved)
            if now != v[node]: return False
            moved = moved or v[node] != old[self.net.state_ids[where]]
        if not moved: return False
        cone, todo = set(), [node]
        while todo:
            x = todo.pop()
            if x not in cone: cone.add(x); todo += fnx.nodi[x][2][fnx.nodi[x][0] == "memr":] if x in fnx.nodi else ()
        import bitwuzla
        import solver
        m = bitwuzla.TermManager(); f = solver.Formula(self.net, fnx, m); depends = set(); terms = f.terms[0]
        for x in sorted(cone):
            if x in extra: depends.add(x); continue
            if x in fnx.nodi and any(a in depends for a in fnx.nodi[x][2][fnx.nodi[x][0] == "memr":]):
                if fnx.nodi[x][0] == "memr": return False   # an address that depends on them: it is left out
                depends.add(x); continue
            terms[x] = m.mk_bv_value(m.mk_bv_sort(fnx.larghezze[x]), v[x])
        if node not in depends: return False
        ask = solver.new_solver(m); ask.assert_formula(m.mk_term(bitwuzla.Kind.EQUAL, [f.term(node), m.mk_bv_value(m.mk_bv_sort(fnx.larghezze[node]), wanted)])); return ask.check_sat() == bitwuzla.Result.SAT

    def everything(self, state):
        """function (variable, element): the state of Verilator, or ours for what cannot be read there"""
        state = {**state, **self.ref.read_latches()}; return lambda v, k: state[v][k] if v in state else self.value(v, k)

    def align(self, state):
        """gives the state of Verilator, {variable: [value of every element]}, to every register, also to those that the translation has added"""
        if not self.v2: return
        net, R = self.net, self.v2.inner.R; state = {**state, **self.ref.read_latches()}; leaf = net.reader(self.everything(state), self.ref.now, self.v2.i.tick_reale())
        words = {v: state[v] if v in state else self.values(v, net.shape(v).words()) for v in {*net.memory_ids, *(v for v, _ in net.state_ids)}}   # if Verilator has removed it: ours, with what was about to change
        for v, x in words.items():
            if v in net.memory_ids: self.v2.inner.M[self.v2.mems[net.memory_ids[v]]][:] = x
        for (v, k), i in net.state_ids.items(): R[self.v2.regs[i]] = words[v][k]
        for i, r in net.added_ids.items(): R[self.v2.regs[r]] = leaf(i)
        self.v2.i.imposta({}); self.settle()


LIMITS = 13   # the seed of the comparison that shows the scenes of solver.Limits, one in each tick


def compare(ref, net, fnx, seed, ticks, resets, scatter, lowered=False, junk=None, late=(), follow=False, free=None):
    """[(tick, kind, name, ours, theirs)]. junk: a second translation (net, fnx) made with Runner.junk; when all the bits that differ depend on its extra inputs, the kind
    of the difference is "undefined". late: registers (variable, element) and memories that are not compared (see Netlist.watch); follow: every tick starts from the state of
    Verilator, because one of those may have got a value that Verilator does not define, and nobody has seen it. free: a translation like junk, for a model whose registers
    cannot be read: TWINS copies of it go on from the beginning, each with its own values in the extra inputs, and an output is "undefined" in the bits where they are not all equal"""
    out = []; ref.start()
    data = [(x, s.width) for n, s in ref.inputs if n not in fnx.clocks and n not in ref.clocks for x in ports(n, s)]
    still = [n for _, n, _ in fnx.ingressi if n in ref.clocks]   # clocks that the translation does not need: they go on with their period, never at random
    scenes = [({}, False), *ref.limits.ticks(ticks if ticks < 100 else 1 << 30)] if seed == LIMITS and ref.limits else []   # few ticks: a large memory
    if seed == LIMITS: ticks = len(scenes) if len(scenes) > 1 else 0
    follow_clock = {x for v in net.clock_outputs for x in ports(net.outputs[v], net.shape(v))}   # only the clock: ours is worth the level before the edge, always
    ours = Side(ref, net, fnx, lowered); second = Side(ref, *junk, lowered) if junk else None; twins = [Side(ref, *free, lowered) for _ in range(TWINS)] if free else []; other = random.Random(seed + 1); loose = {}; unborn = {}

    def given(k):
        d = {}; r = random.Random(f"{seed} {k}"); scene, exact = ({}, scenes[k][0]) if scenes else (ref.aims.scene(seed, k), {})   # the same inputs for every model of the circuit, however many registers it shows
        for n in still: d[n] = ref.now[n]
        for n, w in data:
            if n in exact: d[n] = exact[n]
            elif n in resets: d[n] = ref.now[n] ^ int(k > 0 and r.random() < (0.25 if scatter or 2 * k > ticks else 0.05))   # a reset changes rarely, so that the circuit also runs, then often
            else: d[n] = ref.now[n] if k % 3 and n not in scene and r.random() < 0.7 else chosen_value(r, w, ref.aims.alone.get(n), ref.numbers, scene.get(n))   # two ticks out of three most inputs stay as they are: what is wrong because of one that has changed alone is seen only there
        return d

    def outputs(x):
        """[(kind, name, where, ours, theirs)] of the outputs that differ"""
        before, a = {}, ours.outputs(x)
        for k, t in enumerate(twins):   # the first copy has all 0 and the second all 1; then eight pairs of opposite values, so that no bit stays the same by chance, and some of the special ones
            before = {n: -k & (1 << w) - 1 if k < 2 else some(other, w, {*x.values()}) if k >= 18 else before[n] ^ (1 << w) - 1 if k % 2 else other.getrandbits(w) for n, w in t.junk}; y = t.step({**x, **before})
            for n in a.keys() & y.keys(): loose[n] = loose.get(n, 0) | y[n] ^ a[n]   # ours is one of them: the value of the standard may be the only one that no copy has
        theirs = ref.read_outputs()
        for n, v in theirs.items(): ref.note(n, v)
        found = [("undefined" if not (v ^ a[n]) & ~loose.get(n, 0) else "output", n, n, a[n], v) for n, v in theirs.items() if v != a[n]]; loose.clear(); return found

    def seen(k, x):
        """tells the limits what the circuit has in this tick"""
        if not ref.limits or lowered or net is not ref.limits.net or ref.unseen or not ref.state and fnx.regs: return
        v = ours.v2; get = lambda m, at: v.inner.M[v.mems[m]][at] if at < fnx.mems[m]["profondita"] else 0   # noqa: E731
        ref.limits.look(k, {i: x.get(n, 0) for i, n, _ in fnx.ingressi} | ({i: v.inner.R[v.regs[i]] for i in fnx.regs} if v else {}), get)

    def state(k):
        """the same for registers and memories; after a difference our translation goes on from the state of Verilator"""
        ours.settle(); theirs, found = ref.read_state(), []
        if ref.unseen: return [], {}
        for v, words in theirs.items():
            if v in net.registers and v not in net.memory_ids and k >= 0:
                for j, x in enumerate(words):
                    if (v, j) in net.live: ref.note((v, j), x)
            mine = ours.values(v, len(words))
            if mine == words or v in late: continue
            for j, (a, x) in enumerate(zip(mine, words)):
                if a not in (None, x) and (v, j) not in late: found.append(("memory" if v in net.memory_ids else "register", net.names[v] + (f"[{j}]" if net.shape(v).dims else ""), (v, j), a, x))
        if found or follow and k >= 0: ours.align(theirs)
        if k < 0: unborn.update((x[2], x[4]) for x in found if x[2][0] in net.unset and x[2] not in net.state_ids)
        found = [x for x in found if x[2][0] not in net.unset or k >= 0 and unborn.get(x[2]) != x[4]]   # before the first tick some variables have no value yet, and one that no process ever writes keeps what was in memory
        return found, theirs

    def report(k, x, found, theirs=None):
        """puts the differences of a tick in `out`, after looking at which bits depend on the extra inputs; then the second translation goes on from Verilator's state"""
        before = second.save() if second else None; free = second.changing(before, x, found, random.Random(f"{seed} {k} extra")) if second and found and k >= 0 else {}
        out.extend((k, "undefined" if not (a ^ b) & ~free.get(where, 0) else kind, n, a, b) for kind, n, where, a, b in found)
        if second and second.v2 and theirs is not None:   # without registers of its own (one that nothing writes may be an extra input there) it has nothing to go on from
            if k >= 0: second.step(x)
            second.align(theirs)
    if not ours.v2:
        for k in range(ticks): ref.send(**{n: level(p, f, k) for n, (p, f) in ref.clocks.items()}); x = given(k); ref.send(**x); seen(k, x); report(k, x, outputs(x))
        return out
    report(-1, {}, *state(-1))
    used = {x for x, _ in fnx.dom_reg.values()} | {x for l in fnx.dom_memw.values() for x, _ in l}; last = -1; i = ours.v2.i
    for k in range(ticks):
        t = i.tick_reale()
        if scenes: x = given(k)
        if scatter and k and (not scenes or scenes[k][1]):   # the circuit goes on from a state chosen at random, with the clocks still where the last tick has left them
            if scenes: ref.send(**{**x, **{w[1]: v for w, v in scenes[k][0].items() if w[0] == "old"}})   # the scene is at rest: nothing starts because these inputs have changed. One of proof.py says also what they were worth before
            old = ref.read_state(); held = net.held(ours.everything(old), ref.now, t); new = {}; scene, exact = ({}, scenes[k][0]) if scenes else (ref.aims.scene(seed, k), {})   # the one that the inputs have
            for v, (_, _, words, w) in zip(ref.state, ref.layout.fields):
                r = random.Random(f"{seed} {k} {net.names[v]}"); leaf = [("mem", ref.net.memory_ids[v])] * words if v in ref.net.memory_ids else [ref.net.state_ids.get((v, j)) for j in range(words)]   # as the aims call them: `net` may be another translation, with other numbers. The same values for every model that has this variable
                if v in net.memory_ids and words > LARGE: new[v] = [r.getrandbits(w) for _ in range(words)] if k == 1 else old[v]
                else: new[v] = [old[v][j] if (v, j) in held or v not in net.memory_ids and (v, j) not in net.live or r.random() < (0 if leaf[j] in scene and v not in net.memory_ids else 0.2) else chosen_value(r, w, ref.aims.alone.get(leaf[j]), ref.numbers, scene.get(leaf[j]) if v not in net.memory_ids or r.random() < 0.7 else None) for j in range(words)]
            new = {v: list(words) for v, words in new.items()}
            for v in net.tree.halves.keys() & new.keys(): new[v] = [x & (bits := net.driven_bits(v, j)) | old[v][j] & ~bits for j, x in enumerate(new[v])]   # the other bits are a wire: Verilator would not work it out again
            for where, value in exact.items():
                if where[0] in new and where not in held: bits = net.driven_bits(where[0], where[1]); new[where[0]][where[1]] = value & bits | old[where[0]][where[1]] & ~bits   # a bit that nobody writes never changes
            asked = new; ref.write_state(asked); new = ref.read_state()
            if exact and any(new[v][j] != old[v][j] for v in new if v not in net.memory_ids for j in range(len(new[v])) if (v, j) not in net.state_ids and (v, j) not in net.views):
                ref.write_state(old); ref.write_state(old)   # back to where it was, twice: the first one may start processes. Then what the registers start when they get their values starts again
                ref.write_state({v: old[v] if v in net.latches or v not in net.memory_ids and not any((v, j) in net.state_ids for j in range(len(x))) else x for v, x in asked.items()}); new = ref.read_state()   # something that never changes has changed: a latch had a value that it cannot have, and a clock made of it has moved
            for side in (ours, second) if second else (ours,): side.align(new)
        found = []
        for u in range(last, t):   # the edges where our circuit has nothing to do, with the inputs of the tick before. If the translation has lost what an output does with the level of a clock, this is the only place where it is seen; not in every tick, because it costs as much as the rest
            if u > last:
                if edges(ref.clocks, u) & used: out.append((k, "clock", f"tick {u}", 0, 1)); return out
                ref.send(**{n: level(p, f, u) for n, (p, f) in ref.clocks.items()})
            if k and not twins and (k < 12 or k % 4 == 0) and (u == last or edges(ref.clocks, u)):
                there = {n: ref.now[n] for _, n, _ in fnx.ingressi}; more = [y for y in outputs(there) if y not in found and y[1] not in follow_clock]; found += more
                if more: report(k, there, more)   # which bits are not defined depends on the inputs: these are the old ones
        x = x if scenes else given(k); ref.send(**x); seen(k, x); found = [y for y in outputs(x) if y not in found]; ours.v2.i.fronte()
        ref.send(**{n: level(p, f, t) for n, (p, f) in ref.clocks.items()}); last = t
        more, theirs = state(k); report(k, x, found + more, theirs)
    return out
