import sys
o="/tmp/rev_g13_a/findings/perf/"
def w(n,t): open(o+n+".sv","w").write(t)
for N in (100,200,500,1500):
    w(f"ch{N}",f"""module cell_{N}(input clk, input [7:0] i, d, output [7:0] o, output reg [7:0] q);
 integer k; wire [7:0] t = i ^ d; assign o = (t << 1) + i; always @(posedge clk) for (k=0;k<8;k=k+1) q[k] <= o[7-k];
endmodule
module ch{N}(input clk, input [7:0] a, output [7:0] y); wire [7:0] c [0:{N}]; wire [7:0] q [0:{N}]; assign c[0] = a; assign q[0] = 0;
 genvar g; generate for (g=0; g<{N}; g=g+1) begin : l wire [7:0] ci, co, qq; assign ci = c[g]; assign c[g+1] = co; assign q[g+1] = qq; cell_{N} u(.clk(clk), .i(ci), .d(q[g]), .o(co), .q(qq)); end endgenerate assign y = q[{N}]; endmodule
""")
    # separate wires, no arrays
    s=[f"module cel_{N}(input clk, input [7:0] i, d, output [7:0] o, output reg [7:0] q);\n integer k; wire [7:0] t = i ^ d; assign o = (t << 1) + i; always @(posedge clk) for (k=0;k<8;k=k+1) q[k] <= o[7-k];\nendmodule",f"module fl{N}(input clk, input [7:0] a, output [7:0] y);", " wire [7:0] "+", ".join(f"c{i}, q{i}" for i in range(N+1))+";"," assign c0 = a; assign q0 = a;"]
    s+=[f" cel_{N} u{i}(clk, c{i}, q{i}, c{i+1}, q{i+1});" for i in range(N)]+[f" assign y = q{N}; endmodule\n"]
    w(f"fl{N}","\n".join(s))
for N,G in ((300,1),(300,32)):
    s=[f"module gt{N}_{G}(input clk, input [7:0] a, output [7:0] y);", " reg [7:0] r = 0; always @(posedge clk) r <= r + a; wire [7:0] "+", ".join(f"c{i}" for i in range(N+1))+";"," assign c0 = r;"]
    s+=[f" assign c{i+1} = (c{i} ^ r) + {i%7};" for i in range(N)]+[f" reg [7:0] z{k}=0; reg e{k}=0; always @(negedge clk) e{k} <= c{N-k}[0]; wire g{k} = c{N-k}[1] & c{N-k}[2]; always @(posedge g{k}) z{k} <= z{k} + 1;" for k in range(G)]+[" assign y = "+" ^ ".join(f"z{k}" for k in range(G))+"; endmodule\n"]
    w(f"gt{N}_{G}","\n".join(s))
