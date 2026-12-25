import sys,os
D=sys.argv[1]
P="input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z"
W="wire [31:0] n=~(a<9'd3);\n"; X="((n>>a[4:0])>>i)"
C={
"base":f"assign x={X}; assign y=0; assign z=0;",
"two":f"assign x={X};\n assign y={X};\n assign z=y+1;",
"two2":f"assign x={X};\n assign y={X}^b;\n assign z={X}^{{b,3'd1}};",
"ffs":f"always_ff @(posedge clk) x<={X};\n always_ff @(posedge clk) y<={X};\n always_ff @(posedge clk) z<={X}+1;",
"ffwire":f"wire [31:0] w={X};\n wire [31:0] v={X};\n always_ff @(posedge clk) x<=w;\n always_ff @(posedge clk) y<=v^1;\n assign z=v+w;",
"inst":f"sub u(a,i,x);\n sub v(a,i,y);\n sub w({{22'b0,b}},i,z);\nendmodule\nmodule sub(input [30:0] a, input [1:0] i, output [31:0] y);\n {W} assign y={X};",
"mem":f"logic [31:0] m[4];\n always_ff @(posedge clk) m[i]<={X};\n assign x=m[0];\n assign y=m[a[1:0]];\n assign z={X};",
"cond":f"always_comb begin x=0;\n y=0;\n if ({X} > 32'hffff)\n begin x=1;\n end\n case ({X})\n 32'hffffffff: y=1;\n default: y=2;\n endcase\n end\n assign z=0;",
"swap":f"logic [31:0] t;\n always_comb begin t={X};\n x=t;\n t=t^b;\n y=t;\n t={X};\n z=t;\n end",
"mix":f"wire [31:0] w={X};\n logic [31:0] q;\n always_ff @(posedge clk) if (s) q<=w;\n assign x=q;\n assign y=s?w:q;\n assign z={{w[7:0],w[31:8]}};",
"part":f"assign {{x[15:0],y[31:16]}}={X};\n assign x[31:16]=16'({X}>>16);\n assign y[15:0]=16'({X});\n assign z=0;",
"st":f"typedef struct packed {{logic [31:0] p,q;}} t;\n t r;\n assign r.p={X};\n assign r.q={X}^b;\n assign x=r.p, y=r.q;\n assign z=r.p+r.q;",
"arr":f"logic [31:0] r[3];\n assign r[0]={X};\n assign r[1]={X}>>1;\n assign r[2]=b;\n assign x=r[0], y=r[1];\n assign z=r[i];",
"tern":f"assign x=s?{X}:b;\n assign y=s?b:{X};\n assign z=|{X}?a:b;",
"clkd":f"wire e={X}>32'hffff;\n wire g=clk&e;\n always_ff @(posedge g) x<=b;\n always_ff @(posedge clk) if (e) y<=b;\n assign z=e;",
}
for n,b in C.items(): open(f"{D}/v_{n}.sv","w").write(f"//T v_{n}\nmodule v_{n}({P});\n {'' if n=='inst' else W} {b}\nendmodule\n")
