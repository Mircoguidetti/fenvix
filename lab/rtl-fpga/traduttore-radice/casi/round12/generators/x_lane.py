"""arrays of latches or wires whose elements are written in pieces by different processes, at positions that change, and read whole"""
def module(name, r):
    n = r.choice((2, 4, 4, 3, 5)); ib = {2: 1, 3: 2, 4: 2, 5: 3}[n]; lanes = r.choice((2, 2, 3)); lw = r.choice((1, 2, 3)); w = lanes * lw; procs = []
    ix = lambda: r.choice(("i", "i", "j", str(r.randrange(n)), "k ^ i"))
    for l in range(lanes):
        kind = r.random(); part = f"[{l*lw+lw-1}:{l*lw}]" if r.random() < 0.6 else f"[{l*lw} +: {lw}]"
        val = lambda: r.choice((f"d[{l*lw} +: {lw}]", f"~d[{l*lw} +: {lw}]", f"e[{lw-1}:0]", f"{lw}'({r.randrange(1 << lw)})", f"m2[{ix()}][{lw-1}:0]"))
        if kind < 0.35: procs.append(f"always_latch if (we[{l}]{r.choice(('', ' & clk', ' & ~clk'))}) m[{ix()}]{part} = {val()};")
        elif kind < 0.6: procs.append(f"always @* begin for (int z = 0; z < {n}; z++) m[z]{part} = {val()}; if (we[{l}]) m[{ix()}]{part} = {val()}; end")
        elif kind < 0.75: procs.append(f"always @* begin if (we[{l}]) for (int z = 0; z < {n}; z++) if (z != {ix()}) m[z]{part} = {val()}; end")
        elif kind < 0.88: procs.append(f"for (genvar g = 0; g < {n}; g++) begin : l{l} assign m[g]{part} = {val().replace('i]', 'g]')}; end")
        else: procs.append(f"always @* begin if (we[{l}]) m[{ix()}]{part} = {val()}; else m[{ix()}]{part} = {val()}; end")
    r.shuffle(procs); body = "\n  ".join(procs)
    rd = r.choice(("m[i] ^ m[j]", "m[k]", "m[i] + 1'b1", "we[0] ? m[i] : m[j]"))
    return (f"""module {name}(input clk, input [{ib-1}:0] i, j, k, input [{w-1}:0] d, e, input [2:0] we, output [{w-1}:0] o, output logic [{w-1}:0] q);
  logic [{w-1}:0] m [0:{n-1}]; logic [{w-1}:0] m2 [0:{n-1}];
  {body}
  always @(posedge clk) begin m2[{r.choice('ijk')}] <= {r.choice(('d', 'm[i]', 'e ^ m[k]'))}; if (we[0]) m2[{r.choice(('i', 'j', '0'))}][{r.randrange(w)}] <= e[0]; q <= {rd}; end
  assign o = {rd};
endmodule
""", "clk=2")
