import sys,os
D=sys.argv[1]
P="input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z"
X="(((~(a < 9'd3)) >> a[4:0]) >> i)"; X2="(((~(a < 9'd3)) >> a[4:0]) >>\n i)"
C={
"base":f"assign x={X}; assign y=0; assign z=0;",
"two":f"assign x={X};\n assign y={X};\n assign z=y+1;",
"two2":f"assign x={X};\n assign y={X}^b;\n assign z={X}^{{b,3'd1}};",
"ffs":f"always_ff @(posedge clk) x<={X};\n always_ff @(posedge clk) y<={X};\n always_ff @(posedge clk) z<={X}+1;",
"ffwire":f"wire [31:0] w={X};\n wire [31:0] v={X};\n always_ff @(posedge clk) x<=w;\n always_ff @(posedge clk) y<=v^1;\n assign z=v+w;",
"inst":f"sub u(a,i,x);\n sub v(a,i,y);\n sub w({{22'b0,b}},i,z);\nendmodule\nmodule sub(input [30:0] a, input [1:0] i, output [31:0] y);\n assign y={X};",
"mem":f"logic [31:0] m[4];\n always_ff @(posedge clk) m[i]<={X};\n assign x=m[0];\n assign y=m[a[1:0]];\n assign z={X};",
"fn":f"function automatic [31:0] f(input [30:0] a, input [1:0] i);\n f={X};\n endfunction\n assign x=f(a,i);\n assign y=f(a,i);\n assign z=f({{22'b0,b}},i);",
"fnff":f"function automatic [31:0] f(input [30:0] a, input [1:0] i);\n logic [31:0] t;\n t={X};\n return t;\n endfunction\n always_ff @(posedge clk) begin x<=f(a,i);\n y<=f(a,2'd1);\n end\n always_comb begin z=f(a,i);\n end",
"ifc":f"wire [31:0] w={X};\n always_ff @(posedge clk) if (w[31]) x<=b; else x<=a;\n always_comb begin y=b;\n if (w[30])\n y=1;\n end\n assign z=0;",
"cond":f"always_comb begin x=0;\n y=0;\n if ({X} > 32'hffff)\n begin x=1;\n end\n case ({X})\n 32'hffffffff: y=1;\n default: y=2;\n endcase\n end\n assign z=0;",
"idx":f"logic [31:0] m[4];\n always_ff @(posedge clk) m[2'({X}>>30)]<=b;\n assign x=m[1];\n assign y=m[2'({X}>>30)];\n assign z=m[3];",
"clk":f"wire g=clk & 1'({X}>>31);\n always_ff @(posedge g) x<=b;\n assign y=0;assign z=0;",
"gen":f"logic [31:0] w[3];\n for (genvar g=0;g<3;g++) assign w[g]=(((~(a < 9'd3)) >> a[4:0]) >> g);\n assign x=w[0], y=w[1], z=w[2];",
"genff":f"for (genvar g=0;g<3;g++) begin:G logic [31:0] q;\n always_ff @(posedge clk)\n q<=(((~(a < 9'd3)) >> a[4:0]) >> i)+g;\n end\n assign x=G[0].q, y=G[1].q, z=G[2].q;",
"part":f"assign {{x[15:0],y[31:16]}}={X};\n assign x[31:16]=16'({X}>>16);\n assign y[15:0]=16'({X});\n assign z=0;",
"swap":f"logic [31:0] t;\n always_comb begin t={X};\n x=t;\n t=t^b;\n y=t;\n t={X};\n z=t;\n end",
"mix":f"wire [31:0] w={X};\n logic [31:0] q;\n always_ff @(posedge clk) if (s) q<=w;\n assign x=q;\n assign y=s?w:q;\n assign z={{w[7:0],w[31:8]}};",
"st":f"typedef struct packed {{logic [31:0] p,q;}} t;\n t r;\n always_ff @(posedge clk) begin r.p<={X};\n r.q<=r.p;\n end\n assign x=r.p, y=r.q;\n assign z=0;",
"arr":f"logic [1:0][31:0] r;\n always_ff @(posedge clk) begin r[0]<={X};\n r[1]<=b;\n end\n assign x=r[0], y=r[1];\n assign z=r[i[0]];",
"tab":f"always_comb begin\n x=(((~(i<1))>>i)>>1);\n y=(((~(i<1))>>i)>>1);\n z=(((~(i<1))>>i)>>s);\n end",
}
for n,b in C.items(): open(f"{D}/u_{n}.sv","w").write(f"//T u_{n}\nmodule u_{n}({P});\n {b}\nendmodule\n")
