primitive M(q, x, y, s); output q; input x, y, s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire y; M m(y, a[0], a[1], c); assign o = y; assign e = c ? a[1] : a[0];
endmodule
