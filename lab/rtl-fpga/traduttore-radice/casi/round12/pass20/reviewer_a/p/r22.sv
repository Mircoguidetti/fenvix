interface I(input clk); logic [7:0] d, q; modport m(input clk, d, output q); endinterface module v(I.m x); always_ff @(posedge x.clk) x.q <= x.d + 1; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i1(clk); assign i1.d = a; v v1(i1); assign o = i1.q; logic [7:0] z; always_ff @(posedge clk) z <= a + 1; assign e = z;
endmodule
