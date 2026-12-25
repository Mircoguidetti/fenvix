import sys; F="/tmp/rev_g15_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import scale
J="\n".join
def mod(ports, body): return f"module t(input clk, {ports});\n{body}\nendmodule\n"
A={
 "mod_writes": (32, lambda n: mod("input [11:0] a, input [7:0] d, input we, output logic [199:0] o", f" always_ff @(posedge clk) if (we) for (int i=0;i<{n};i++) o[(a+i)%197] <= d[i%8];")),
 "mod_writes_wide": (32, lambda n: mod("input [11:0] a, input [7:0] d, input we, output logic [199:0] o", f" always_ff @(posedge clk) if (we) for (int i=0;i<{n};i++) o[(a*3+i)%197 +: 4] <= d[3:0];")),
 "mod_copies": (32, lambda n: mod(f"input [11:0] a, input [7:0] d, input we, output logic [{16*n-1}:0] o", f" for (genvar g=0;g<{n};g++) always_ff @(posedge clk) if (we) o[16*g + (a+g)%13 +: 4] <= d[3:0];")),
 "undriven_logic": (300, lambda n: mod(f"input [{n-1}:0] a, output logic [{n-1}:0] o", J(f" logic [3:0] w{i}; always_comb w{i}[1:0] = {{2{{a[{i}]}}}}; assign o[{i}] = ^w{i};" for i in range(n)))),
 "comb_negedge": (60, lambda n: mod(f"input [{n-1}:0] a, d, output logic [{n-1}:0] y", J(f" logic l{i} = 1; always_comb l{i} = a[{i}] & {f'l{i-1}' if i else '1'}; wire g{i} = l{i} ^ a[{(i*7)%n}]; always_ff @(negedge g{i}) y[{i}] <= d[{i}];" for i in range(n)))),
 "latch_chain": (30, lambda n: mod(f"input [{n-1}:0] a, input d, output logic [{n-1}:0] y", J(f" logic l{i}; always_latch if ({'clk' if i%2 else '!clk'}) l{i} = {f'l{i-1}' if i else 'd'} ^ a[{i}]; assign y[{i}]=l{i};" for i in range(n)))),
 "comb_array_clocks": (32, lambda n: mod(f"input [{n-1}:0] a, d, output logic [{n-1}:0] y", f" logic [{n-1}:0] l; for (genvar i=0;i<{n};i++) begin always_latch if (!clk) l[i] = a[i]; wire g = clk & l[i]; always_ff @(posedge g) y[i] <= d[i]; end")),
 "handshake_comb": (60, lambda n: mod(f"input [{n-1}:0] a, output logic [{n-1}:0] y", f" logic [{n-1}:0] v, r; always_comb for (int i=0;i<{n};i++) r[i] = !v[i] | a[i]; always_ff @(posedge clk) for (int i=0;i<{n};i++) if (r[i]) v[i] <= a[(i+1)%{n}]; assign y=v;")),
}
scale.FAMILIES.clear(); scale.FAMILIES.update({k:v for k,v in A.items() if len(sys.argv)<2 or k in sys.argv[1:]})
sys.exit(scale.main(["1/1","1"]))
