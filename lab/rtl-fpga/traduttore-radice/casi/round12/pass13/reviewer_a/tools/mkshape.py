S={ # name: (unit body, needs)
"gate":"wire en2 = d[0] & q[1]; reg l; always_latch if (!clk) l = en2; wire g = clk & l; always @(posedge g) q <= d + 1;",
"arst":"wire r = ~rst_n; wire r2 = r | sft; always @(posedge clk or posedge r2) if (r2) q <= 0; else q <= d + 1;",
"mem":"reg [7:0] m [0:15]; always @(posedge clk) begin if (sft) m[d[3:0]] <= d; q <= m[d[7:4]]; end",
"div":"reg [7:0] a, b; always @(posedge clk) begin a <= d; b <= d ^ q; q <= a / b; end",
"fn":"function [7:0] f(input [7:0] x); integer i; begin f = 0; for (i=0;i<8;i=i+1) f[i] = x[7-i]; end endfunction always @* if (sft) t = f(d); else t = d; reg [7:0] t; always @(posedge clk) q <= f(t) + 1;",
"idx":"reg [7:0] m [0:3]; always @(posedge clk) begin m[d] <= q; q <= m[d[1:0]] + 1; end",
"init":"reg s; initial begin s = 1; s <= 0; end always @(posedge clk) begin s <= d[0]; q <= d + s; end",
"tie":"wire on = 1; reg [7:0] z; always @(posedge clk or posedge on) if (on) z <= 3; else z <= d; always @(posedge clk) q <= z + d;",
"cw":"wire [7:0] w; assign w[3:0] = 0; assign w[7:4] = d[3:0]; always @(posedge clk) q <= w ^ q;",
}
import sys
N=int(sys.argv[1])
for k,b in S.items():
    n=f"s_{k}{N}"; open(f"/tmp/rev_g13_a/findings/perf/{n}.sv","w").write(f"""module {n}_u(input clk, rst_n, sft, input [7:0] d, output reg [7:0] q); {b} endmodule
module {n}(input clk, rst_n, sft, input [7:0] d, output [7:0] y); wire [7:0] c [0:{N}]; assign c[0] = d; assign y = c[{N}];
  genvar g; generate for (g = 0; g < {N}; g = g + 1) begin : l {n}_u u(clk, rst_n, sft, c[g], c[g+1]); end endgenerate
endmodule
""")
