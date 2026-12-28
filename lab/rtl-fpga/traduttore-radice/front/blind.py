"""Is there a comparison whose limit the bench never tries? Every shape of the left side with every shape of the right side: in the translation the comparison is put wrong at its limit, or taken away, and the
judge must say "different". `mutants.py` does the same by chance; here nothing is left out.

  python3 -I blind.py [PART/PARTS] [JOBS] [SHAPE...]
Prints the mistakes that nobody has seen, those of KNOWN apart. A result that is not "different" where the two circuits are the same (`a - a < K`) does not come up: the two sides never have an input in common."""
import os
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import check  # noqa: E402
from mutants import OTHER  # noqa: E402

# 32 bits made of the inputs {0} and {1} (32 bits), {2} and {3} (8 bits), {4} (1 bit)
SHAPES = {"input": "{0}", "register": "r{0}", "number": "32'd20", "wider": "32'({2})", "signed wider": "32'($signed({2}))", "sum": "{0} + {1}", "sum with less": "{0} + 32'({2})", "sum with a sign": "{0} + 32'($signed({2}))",
          "three": "{0} + {1} + 32'({2})", "difference": "{0} - {1}", "difference with less": "32'({2}) - {0}", "xor": "{0} ^ {1}", "product": "32'({2}) * 32'({3})", "large product": "{0} * {1}", "product and sum": "32'({2}) * 32'({3}) + {0}",
          "product minus one": "32'({2}) * 32'({3}) - 1", "times a number": "{0} * 10", "quotient": "{0} / 32'({2})", "quotient by a number": "{0} / 10", "remainder": "{0} % 32'({2})", "remainder by a number": "{0} % 1000",
          "left": "{0} << {2}[4:0]", "right": "{0} >> {2}[4:0]", "right by a number": "{0} >> 3", "pieces": "{{{2}, {0}[15:0], {3}}}", "choice": "{4} ? {0} : {1}", "choice of sums": "{4} ? {0} + 4 : {0} + 32'({2})", "memory": "m{4}[{2}[3:0]]",
          "mask": "{0} & 32'hffff_f000", "mask that changes": "{0} & {1}", "bytes": "{{{0}[7:0], {0}[15:8], {0}[23:16], {0}[31:24]}}", "how many ones": "32'($countones({0}))", "smaller": "({0} < {1} ? {0} : {1})", "without sign": "({0}[31] ? -{0} : {0})", "gray": "{0} ^ ({0} >> 1)"}
WAYS = {"==": "({0}) == ({1})", "<": "({0}) < ({1})", "<=": "({0}) <= ({1})", "signed <": "$signed({0}) < $signed({1})"}
APART = "the two sides are never equal: at the limit there is nothing to see"
KNOWN = {**{(*sides, way, "limit"): APART for sides in (("number", "mask"), ("mask", "number")) for way in WAYS},
         **{(*sides, way, "limit"): "to be equal a product has to end with twelve zeros less one: an equation that the bench does not solve" for sides in (("product minus one", "mask"), ("mask", "product minus one")) for way in WAYS}}   # {(left, right, way, mistake): why it is not seen}


def circuit(left, right, way):
    a, b = (SHAPES[x].format(*(n + str(k) for n in ("a", "b", "c", "d", "e"))) for k, x in enumerate((left, right)))
    ports = ", ".join(f"input [31:0] a{k}, b{k}, input [7:0] c{k}, d{k}, input e{k}" for k in (0, 1)); held = " ".join(f"ra{k} <= a{k};" for k in (0, 1))
    return f"""module t(input clk, input w, input [3:0] at, input [31:0] x, {ports}, output y, output reg [31:0] q);
  reg [31:0] ra0, ra1, me0 [0:15], me1 [0:15]; wire hit = {WAYS[way].format(a, b)}; assign y = hit;
  always @(posedge clk) begin {held} if (w) begin me0[at] <= x; me1[at] <= ~x; end if (hit) q <= x; end
endmodule
"""


def main(a):
    part, parts = map(int, a.pop(0).split("/")) if a and "/" in a[0] else (0, 1); jobs = int(a.pop(0)) if a else os.cpu_count(); start = time.time()
    work = [(x, y, w, m) for x in SHAPES for y in SHAPES for w in WAYS for m in ("limit", "lost") if not (x == y == "number") and not (w == "==" and m == "limit") and (not a or {x, y} & set(a))][part::parts]
    with tempfile.TemporaryDirectory(prefix="blind_") as d, ThreadPoolExecutor(jobs) as pool:
        def one(job):
            x, y, way, mistake = job; f = os.path.join(d, "_".join(job).replace(" ", "-").replace("<", "l").replace("=", "e") + ".sv")
            with open(f, "w") as h: h.write(circuit(x, y, way))

            def spoil(fnx):
                asked = [i for i, n in fnx.nodi.items() if n[0] in ("eq", "ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge")]; i = max(asked, default=None)   # the last one: the others are inside of the two sides
                if i is None: return "nothing"
                op, w, args, numbers = fnx.nodi[i]; fnx.nodi[i] = ("const", 1, [], [0]) if mistake == "lost" else (OTHER[op] if op[0] == "u" else op[:2] + ("e" if op[2] == "t" else "t"), w, args, numbers); return mistake
            return job, *check.apart(120, [f], "t", spoil=spoil)[:2]
        count = {}
        for job, outcome, text in pool.map(one, work):
            what = "seen" if outcome == "different" else "known" if job in KNOWN else "NOT SEEN"; count[what] = count.get(what, 0) + 1
            if what != "seen": print(what, "|", " | ".join(job), "|", KNOWN.get(job, f"{outcome}: {text.split('|')[-1].strip()[:150]}"), flush=True)
    print("COUNT blind |", len(work), "mistakes", count, f"| {time.time() - start:.0f} s"); return bool(count.get("NOT SEEN"))


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
