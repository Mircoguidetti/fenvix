import sys; sys.path.insert(1,"/tmp/rev_g14_c/tools"); import sc
from scale import many, flat, J; import scale
scale.FAMILIES={
"copies with a comb loop": (100, lambda n: many("logic [7:0] t; always_comb for (int k = 0; k < 8; k++) t[k] = d[7-k] ^ a[i%64]; logic [7:0] q; always_ff @(posedge clk) q <= t; assign o[8*i +: 8] = q;", n)),
"copies with a small shift array": (100, lambda n: many("logic [7:0] p [8]; always_ff @(posedge clk) begin p[0] <= d; for (int k = 1; k < 8; k++) p[k] <= p[k-1]; end assign o[8*i +: 8] = p[7];", n)),
"copies with a part of a field": (100, lambda n: many("typedef struct packed {logic [3:0][7:0] x; logic v;} s; s q; always_ff @(posedge clk) if (a[i%64]) q.x[a[1:0]] <= d; assign o[8*i +: 8] = q.x[a[3:2]];", n)),
"latches of a big module": (300, lambda n: flat(f" logic [{n-1}:0] l, e; always_ff @(posedge clk) e <= {{a, s, d}}; always_latch for (int i = 0; i < {n}; i++) if (!clk) l[i] = e[i] ^ d[i%8]; assign o = l;", n, n)),
"latches one by one that share logic": (100, lambda n: flat(J([" wire [31:0] w0 = a[31:0];", *(f" wire [31:0] w{i} = w{i-1} * 3 + s;" for i in range(1,60)), f" logic [7:0] l [{n}];", *(f" always_latch if (!clk && w59[4:0] == {i%32}) l[{i}] = w{i%60}[7:0];" for i in range(n)), f" assign o = l[a[$clog2({n})-1:0]];"]), n)),
"wires with many drivers of bits": (300, lambda n: f"module t(input clk, input [63:0] a, output [{n-1}:0] o); wire [{n-1}:0] w; for (genvar i = 0; i < {n}; i++) begin : x assign w[i] = a[i%64] ^ (i > 1 ? w[i-2] : 1'b0); end logic [{n-1}:0] q; always_ff @(posedge clk) q <= w; assign o = q; endmodule\n"),
"many initials of one array": (100, lambda n: flat(J([f" logic [7:0] m [{n}];", *(f" initial m[{i}] = {i%256};" for i in range(n)), f" always_ff @(posedge clk) m[a[$clog2({n})-1:0]] <= d; assign o = m[s[$clog2({n})-1:0]];"]), n)),
"rom": (256, lambda n: flat(f" logic [7:0] m [{n}]; initial for (int i = 0; i < {n}; i++) m[i] = i * 7; always_ff @(posedge clk) o <= m[a[$clog2({n})-1:0]];", n)),
"asserts": (100, lambda n: many("logic [7:0] q; always_ff @(posedge clk) begin q <= d; assert (q != 8'(i)) else $error; end assign o[8*i +: 8] = q;", n)),
"past": (50, lambda n: many("logic [7:0] q; always_ff @(posedge clk) q <= $past(d) + a[7:0]; assign o[8*i +: 8] = q;", n)),
"wide mux": (32, lambda n: flat(f" logic [{32*n-1}:0] r; always_ff @(posedge clk) r[32*a[$clog2({n})-1:0] +: 32] <= s; assign o = r[32*d[$clog2({n})-1:0] +: 8];", n)),
}
scale.LEAST=1.5; scale.main(sys.argv[1:])
