`celldefine
module dffx(q, d, ck, rn); output q; input d, ck, rn; reg q; always @(posedge ck or negedge rn) if (!rn) q <= 1'b0; else q <= d; endmodule
`endcelldefine
module lib_celldefine(input clk, input [3:0] d, input r, output [3:0] q); dffx f0(q[0], d[0], clk, r); dffx f1(.q(q[1]), .d(d[1]), .ck(clk), .rn(r)), f2(.q(q[2]), .d(q[1]), .ck(~clk), .rn(1'b1)); dffx f3(.q(q[3]), .d(d[3] ^ q[3]), .ck(clk), .rn()); endmodule
