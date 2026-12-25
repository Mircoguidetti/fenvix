"""more families for scale.py: sc.py [family]"""
import sys; F="/tmp/rev_g14_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); import scale; scale.LEAST=1.5
from scale import many, flat, J
X={
"latch chain": (100, lambda n: flat(J([" logic [7:0] l0; always_latch if (clk) l0 = d;", *(f" logic [7:0] l{i}; always_latch if ({'!' if i%2 else ''}clk) l{i} = l{i-1} + 1;" for i in range(1,n))])+f" assign o = l{n-1};", n)),
"latch array gen": (100, lambda n: f"module t(input clk, input [63:0] a, input [7:0] d, output [7:0] o); logic [7:0] m [{n}]; for (genvar i=0;i<{n};i++) begin: x always_latch if (!clk & a[i%64]) m[i] = d; end assign o = m[a[$clog2({n})-1:0]]; endmodule\n"),
"latch transparent logic": (100, lambda n: flat(J([" logic [7:0] w0; assign w0 = d;", *(f" logic [7:0] l{i}, w{i}; always_latch if (!clk) l{i} = w{i-1}; assign w{i} = l{i} ^ (w{i-1} + l{max(i-3,1)});" for i in range(1,n))])+f" logic [7:0] q; always_ff @(posedge clk) q <= w{n-1}; assign o = q;", n)),
"undriven wires": (300, lambda n: many("wire [7:0] u; logic [7:0] q; always_ff @(posedge clk) q <= u ^ d; assign o[8*i +: 8] = q;", n)),
"writes with computed index": (100, lambda n: flat(J([" logic [7:0] m [16];"," always_ff @(posedge clk) begin", *(f"  if (s[{i%32}]) m[s + {i%16}] <= d + {i%9};" for i in range(n)), " end assign o = m[a[3:0]];"]), n)),
"nested if": (50, lambda n: flat(" always_ff @(posedge clk) begin o <= 0; "+" ".join(f"if (s[{i%32}] ^ a[{i%64}]) begin o <= d + {i%7};" for i in range(n))+" end"*n+" end", n)),
"wide nested div if": (50, lambda n: flat(" int k; always_ff @(posedge clk) begin k <= s; "+" ".join(f"if ((k - {i}) >>> {i%31} != s) o <= d + {i%7};" for i in range(n))+" end", n)),
"counters begin": (100, lambda n: many("logic r = 1; always_ff @(posedge clk) r <= 0; wire rr = r | a[i%64]; logic [7:0] q; always_ff @(posedge clk or posedge rr) if (rr) q <= 0; else q <= q + d; assign o[8*i +: 8] = q;", n)),
"reset tree": (100, lambda n: many("logic [1:0] y; always_ff @(posedge clk or negedge a[0]) if (!a[0]) y <= 0; else y <= {y[0], 1'b1}; logic [7:0] q; always_ff @(posedge clk or negedge y[1]) if (!y[1]) q <= 0; else q <= q + d; assign o[8*i +: 8] = q;", n)),
"one reset many": (300, lambda n: "module t(input clk, input [63:0] a, input [7:0] d, output [%d:0] o); logic [1:0] y; always_ff @(posedge clk or negedge a[0]) if (!a[0]) y <= 0; else y <= {y[0], 1'b1}; for (genvar i=0;i<%d;i++) begin: x logic [7:0] q; always_ff @(posedge clk or negedge y[1]) if (!y[1]) q <= 0; else q <= q + d; assign o[8*i +: 8] = q; end endmodule\n"%(8*n-1,n)),
"divided clock chain": (6, lambda n: flat(J([" wire c0 = clk;", *(f" logic c{i} = 0; always_ff @(posedge c{i-1}) c{i} <= ~c{i};" for i in range(1,n))])+f" always_ff @(posedge c{n-1}) o <= d;", n)),
"fifo": (20, lambda n: many("logic [7:0] m [16]; logic [4:0] wp = 0, rp = 0; wire full = wp - rp == 16, empty = wp == rp; always_ff @(posedge clk) begin if (a[i%64] && !full) begin m[wp[3:0]] <= d; wp <= wp + 1; end if (a[(i+7)%64] && !empty) rp <= rp + 1; end assign o[8*i +: 8] = m[rp[3:0]];", n)),
"signals set twice": (100, lambda n: many("logic e; logic [7:0] q; always_comb begin e = 0; if (a[i%64]) e = 1; end always_ff @(posedge e) q <= d; assign o[8*i +: 8] = q;", n)),
"initial <= loops": (100, lambda n: many("logic [79:0] q; initial q <= 0; always_ff @(posedge clk) for (int k = 0; k < 80; k++) q[k] <= k > 0 ? q[k-1] : a[i%64]; assign o[8*i +: 8] = q[79:72];", n)),
"initial many arrays": (100, lambda n: many("logic [7:0] m [16]; initial for (int k = 0; k < 16; k++) m[k] = k*3; always_ff @(posedge clk) m[a[3:0]] <= d; assign o[8*i +: 8] = m[a[7:4]];", n)),
"functions of wires": (100, lambda n: flat(J([f" wire [7:0] w{i} = {f'w{i-1}' if i else 'd'} * 3 + a[7:0]; always @(posedge clk) begin x{i} = w{i}; if (x{i}[0]) x{i} = x{i} + 1; end logic [7:0] x{i};" for i in range(n)])+f" assign o = x{n-1};", n)),
"interface-like structs": (100, lambda n: flat(f" typedef struct packed {{logic v; logic [7:0] x;}} p_t; p_t p [{n}]; always_ff @(posedge clk) begin p[0] <= '{{v: a[0], x: d}}; for (int i = 1; i < {n}; i++) if (p[i-1].v) p[i] <= p[i-1]; else p[i].v <= 0; end assign o = p[{n-1}].x;", n)),
"iff": (100, lambda n: many("logic [7:0] q; always_ff @(posedge clk iff a[i%64]) q <= q ^ d; assign o[8*i +: 8] = q;", n)),
"arbiter": (32, lambda n: flat(f" logic [{n-1}:0] req, g; always_ff @(posedge clk) req <= {{a, s}} ^ {{{n}{{d[0]}}}}; always_comb begin g = 0; for (int i = 0; i < {n}; i++) if (req[i] && g == 0) g[i] = 1; end logic [{n-1}:0] q; always_ff @(posedge clk) q <= g; assign o = q;", n, n)),
"crossbar": (8, lambda n: f"module t(input clk, input [63:0] a, input [{8*n-1}:0] d, output logic [{8*n-1}:0] o); always_ff @(posedge clk) for (int i = 0; i < {n}; i++) begin o[8*i +: 8] <= 0; for (int j = 0; j < {n}; j++) if (a[(i*5+j)%64]) o[8*i +: 8] <= d[8*j +: 8]; end endmodule\n"),
"two clocks": (100, lambda n: f"module t(input clk, clk2, input [63:0] a, input [7:0] d, output [{8*n-1}:0] o); for (genvar i = 0; i < {n}; i++) begin : x logic [7:0] p, q; always_ff @(posedge clk) p <= d + i; always_ff @(posedge clk2) q <= p; assign o[8*i +: 8] = q; end endmodule\n"),
"comb = chain across clocked": (50, lambda n: flat(J([*(f" logic [7:0] x{i}; always @(posedge clk) x{i} = {f'x{i-1}' if i else 'd'} + 1;" for i in range(n))])+f" assign o = x{n-1};", n)),
}
scale.FAMILIES=X
sys.argv[1:]=sys.argv[1:]
if __name__=="__main__": scale.main(sys.argv[1:])
