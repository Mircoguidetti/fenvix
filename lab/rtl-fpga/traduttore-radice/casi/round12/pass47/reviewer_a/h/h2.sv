primitive mx(o, s, a, b); output o; input s, a, b; table 0 0 ? : 0; 0 1 ? : 1; 1 ? 0 : 0; 1 ? 1 : 1; x 0 0 : 0; x 1 1 : 1; endtable endprimitive
module inv(input a, output y); not (y, a); endmodule
module sdf(input ck, d, sd, rdn, output reg q, output qn); always @(posedge ck or negedge rdn or negedge sd) if (!rdn) q <= 0; else if (!sd) q <= 1; else q <= d; assign qn = ~q; endmodule
module t(input clk, rst_n, set_n, input [3:0] a, b, input s, output [3:0] q, qn, output [3:0] y);
wire [3:0] d; mx m[3:0](d, s, a, b); wire ck2; inv i0(clk, ck2); sdf f[3:0](.ck(ck2), .d(d), .sd(set_n), .rdn(rst_n), .q(q), .qn(qn)); mx (y[0], d[0], a[1], b[1]), (y[1], 1'b0, a[2], b[2]); assign y[3:2] = {s & d[3], &d};
endmodule
