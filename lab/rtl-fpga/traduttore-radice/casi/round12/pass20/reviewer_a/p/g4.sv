primitive P(q, x, y); output q; input x, y; table 1 0 : 1; 0 ? : 0; ? 1 : 0; endtable endprimitive
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire y; P p(y, a[0], a[1]); assign o = y; assign e = a[0] & ~a[1];
endmodule
