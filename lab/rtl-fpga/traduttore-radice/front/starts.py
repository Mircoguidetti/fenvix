"""What is a variable worth at the beginning, when it has a value of its own and something drives it too? Every kind of variable, with every way to give it a value, everything that may drive it and everything that may
read it: Verilator may answer in two ways, and then there must be a note; nothing may be different from all its models.

  python3 -I starts.py [PART/PARTS] [JOBS] [NAME...]                 NAME: only the circuits with all of these pieces
  python3 -I starts.py show KIND VALUE DRIVER READER                 the text of one circuit
Prints the circuits that are not as they should be."""
import collections
import itertools
import os
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import check  # noqa: E402

# the variable: (what is before the module, its declaration with {0} in the place of the value, a value for all of it, its name where it is used)
KINDS = {"variable": ("", "logic [3:0] w{0};", "4'd6", "w"), "piece": ("", "logic [7:0] w{0};", "8'h96", "w[3:0]"), "element": ("", "logic [3:0] w [0:1]{0};", "'{4'd6, 4'd9}", "w[0]"),
         "field": ("", "struct packed {{ logic [3:0] a, b; }} w{0};", "8'h96", "w.b"), "package": ("package p; logic [3:0] w{0}; endpackage\n", "", "4'd6", "p::w"), "output": ("", "", "4'd6", "o2"),
         "interface": ("interface face; logic [3:0] w{0}; endinterface\n", "face f();", "4'd6", "f.w")}
VALUES = {"none": "", "declared": "", "initial": "initial {0} = 4'd6;", "later": "initial {0} <= 4'd6;", "never": "initial if (zero) {0} = 4'd6;", "task": "task put(input [3:0] x); {0} = x; endtask initial put(4'd6);",
          "zero": "initial {0} = 4'd0;", "above": "above up();"}
# what drives it: (a module, what is in the circuit)
DRIVERS = {"register": ("module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule\n", "s u(.clk, .d, .q({0}));"),
           "register with a value": ("module s(input clk, input [3:0] d, output logic [3:0] q = 4'd3); always_ff @(posedge clk) q <= q + d; endmodule\n", "s u(.clk, .d, .q({0}));"),
           "logic": ("module s(input clk, input [3:0] d, output logic [3:0] q); assign q = ~d; endmodule\n", "s u(.clk, .d, .q({0}));"),
           "number": ("module s(input clk, input [3:0] d, output logic [3:0] q); assign q = 4'd5; endmodule\n", "s u(.clk, .d, .q({0}));"),
           "latch": ("module s(input clk, input [3:0] d, output logic [3:0] q); always_latch if (clk) q = d; endmodule\n", "s u(.clk, .d, .q({0}));"),
           "assign": ("", "assign {0} = ~d;"), "assign of a number": ("", "assign {0} = 4'd5;"), "assign of a register": ("", "logic [3:0] k; always_ff @(posedge clk) k <= k + d; assign {0} = k;"),
           "port with a default": ("module s(input [3:0] e = 4'd9, output [3:0] z); assign z = e; endmodule\n", "always_ff @(posedge clk) {0} <= {0} + d; s u(.e({0}), .z(z));"),
           "two levels": ("module s2(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule\nmodule s(input clk, input [3:0] d, output logic [3:0] q); s2 u(.clk, .d, .q(q)); endmodule\n", "s u(.clk, .d, .q({0}));"),
           "nothing, port with a default": ("module s(input [3:0] e = 4'd9, output [3:0] z); assign z = e; endmodule\n", "s u(.e({0}), .z(z));"),
           "nothing, default that is used": ("module s(input clk, input [3:0] e = 4'd9, output logic [3:0] z); always_ff @(posedge clk) z <= z + e; endmodule\n", "s u(.clk, .e({0}), .z(z));"),
           "output that nobody writes": ("module s(output logic [3:0] q = 4'd3); endmodule\n", "s u(.q({0}));"), "output that nobody writes, no value": ("module s(output logic [3:0] q); endmodule\n", "s u(.q({0}));"),
           "clock that never moves": ("module s(input [3:0] e = 4'd9, output [3:0] z); assign z = e; endmodule\n", "wire c0 = 1'b0; always_ff @(posedge c0) {0} <= d; s u(.e({0}), .z(z));"),
           "two ports with defaults": ("module s2(input [3:0] e = 4'd2, output [3:0] z); assign z = e; endmodule\nmodule s(input [3:0] e = 4'd9, output [3:0] z); s2 u(.e, .z); endmodule\n", "s u(.e({0}), .z(z));"),
           "some of the bits": ("", "assign {0}[1:0] = d[1:0];"), "some of the bits of a register": ("", "always_ff @(posedge clk) {0}[1:0] <= d[1:0];")}
READERS = {"output": "assign o = {0};", "initial": "logic [3:0] r; initial r = {0}; always_ff @(posedge clk) if (d == 4) r <= d; assign o = r;", "declared": "logic [3:0] r = {0}; always_ff @(posedge clk) if (d == 4) r <= d; assign o = r;",
           "latch": "logic [3:0] r; always_latch if (!clk) r = {0}; assign o = r;", "list": "logic [3:0] r; always @({0}) r = r + 1; assign o = r;", "register": "logic [3:0] r; always_ff @(posedge clk) r <= r ^ {0}; assign o = r;",
           "clock": "logic [3:0] r; wire c = {0}[0]; always_ff @(posedge c) r <= r + d; assign o = r;"}


WRONG = check.FAILED - {"no witness"} | {"unwarned"}   # an `initial` and something else that drive the same variable: the standard does not allow it, and no model of Verilator has to be right


def circuit(kind, value, driver, reader):
    before, declared, whole, name = KINDS[kind]; text = lambda x: x.replace("{0}", name)   # noqa: E731
    own = f" = {whole}" if value == "declared" else ""; module, drives = DRIVERS[driver]
    up = f"module above; initial t.{name} = 4'd6; endmodule\n" if value == "above" else ""
    return (before.format(own) + module + up + f"module t(input clk, input [3:0] d, output [3:0] o, z, output logic [3:0] o2{own if kind == 'output' else ''});\n  localparam zero = 1'b0; {declared.format(own)}\n  "
            + "\n  ".join(text(x) for x in (VALUES[value], drives, READERS[reader])) + "\nendmodule\n")


def main(a):
    if a and a[0] == "show": print(circuit(*a[1:]), end=""); return 0
    part, parts = map(int, a.pop(0).split("/")) if a and "/" in a[0] else (0, 1); jobs = int(a.pop(0)) if a else os.cpu_count(); start = time.time(); count = collections.Counter(); bad = 0
    work = [x for x in itertools.product(KINDS, VALUES, DRIVERS, READERS) if not (x[0] == "package" and x[1] == "above") and set(a) <= {*x}][part::parts]
    with tempfile.TemporaryDirectory(prefix="starts_") as d, ThreadPoolExecutor(jobs) as pool:
        def one(job):
            f = os.path.join(d, "-".join(job).replace(" ", "_") + ".sv")
            with open(f, "w") as h: h.write(circuit(*job))
            return job, *check.apart(120, [f], "t")[:2]
        for job, outcome, text in pool.map(one, work):
            count[outcome] += 1
            if outcome in WRONG or outcome == "no witness" and job[1] in ("none", "declared"): bad += 1; print(outcome, "|", " | ".join(job), "|", text[:200], flush=True)
    print("COUNT starts |", len(work), "circuits", dict(count), "| wrong:", bad, f"| {time.time() - start:.0f} s"); return bool(bad)


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
