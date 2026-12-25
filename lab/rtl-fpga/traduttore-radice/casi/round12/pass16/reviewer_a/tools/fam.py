import sys
k,n=sys.argv[1],int(sys.argv[2]); J="\n".join
H=f"module t(input clk, input [63:0] a, input [7:0] d, input [31:0] s, output logic [7:0] o);"
F={
"nba":lambda:J([H]+[f" logic [7:0] q{i};" for i in range(n)]+[" always @* begin"]+[f"  q{i} <= d ^ a[{i%50}+:8];" for i in range(n)]+["end always_ff @(posedge clk) o <= "+"^".join(f"q{i}" for i in range(n))+"; endmodule"]),
"nba2":lambda:J([H]+[f" logic [7:0] q{i};" for i in range(n)]+[" always @* begin"]+[f"  q{i} <= {f'q{i-1}' if i else 'd'} ^ a[{i%50}+:8];" for i in range(n)]+[f"end always_ff @(posedge clk) o <= q{n-1}; endmodule"]),
"nbap":lambda:J([H]+[f" logic [7:0] q{i}; always @* q{i} <= {f'q{i-1}' if i else 'd'} ^ a[{i%50}+:8];" for i in range(n)]+[f" always_ff @(posedge clk) o <= q{n-1}; endmodule"]),
"assigns":lambda:J([H]+[f" wire [7:0] q{i}; assign q{i} = {f'q{i-1}' if i else 'd'} === 8'hz ? d : a[{i%50}+:8];" for i in range(n)]+[f" always_ff @(posedge clk) o <= q{n-1}; endmodule"]),
"latinit":lambda:J([H]+[f" logic q{i} = 1; always_latch if (!clk) q{i} = a[{i%64}]; wire g{i} = q{i} & clk; logic [7:0] r{i}; always_ff @(posedge g{i}) r{i} <= d;" for i in range(n)]+[" assign o = "+"^".join(f"r{i}" for i in range(n))+"; endmodule"]),
"rstdeep":lambda:J([H]+[" logic s0 = 1; always_ff @(posedge clk) s0 <= a[0]; wire w0 = s0;"]+[f" wire w{i} = w{i-1} ^ a[{i%64}];" for i in range(1,n)]+[f" logic q{i}; always_ff @(posedge clk or negedge w{n-1-i}) if (!w{n-1-i}) q{i} <= 0; else q{i} <= d[{i%8}];" for i in range(20)]+[" assign o = q0; endmodule"]),
"divs":lambda:J([H.replace("output logic [7:0] o","output logic signed [31:0] o")]+[" wire off = 0;"]+[f" wire signed [31:0] w{i} = {f'w{i-1} + (w{i-1} >>> 2)' if i else '$signed(s)'};" for i in range(n)]+[f" always_ff @(posedge clk) o <= off ? w{n-1} / 7 : w{n-1}; endmodule"]),
"divsm":lambda:J([H.replace("output logic [7:0] o","output logic signed [31:0] o")]+[" wire off = 0; logic signed [31:0] w; always_comb begin w = $signed(s);"]+[f"  w = w + (w >>> 2);" for i in range(n)]+[f" end always_ff @(posedge clk) o <= off ? w / 7 : w; endmodule"]),
"fsm":lambda:J([H]+[" logic [15:0] st, nx; always_comb begin nx = st; case (st)"]+[f"  {i}: if (a[{i%64}]) nx = {(i*7+1)%n}; else if (d == {i%256}) nx = {(i+1)%n};" for i in range(n)]+[" default: nx = 0; endcase end always_ff @(posedge clk) st <= nx; assign o = st[7:0]; endmodule"]),
"clkgates":lambda:J([H]+[f" logic l{i}; always_latch if (!clk) l{i} <= a[{i%64}] & r{(i+1)%n}[0]; wire g{i} = clk & l{i}; logic [7:0] r{i}; always_ff @(posedge g{i}) r{i} <= d + {i};" for i in range(n)]+[" assign o = "+"^".join(f"r{i}" for i in range(n))+"; endmodule"]),
}
print(F[k]())
