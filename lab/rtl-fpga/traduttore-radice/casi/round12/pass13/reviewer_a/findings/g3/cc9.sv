interface cc9_i; logic [7:0] d; logic v; assign v = 1'b0; modport m(output d, input v); modport s(input d, output v); endinterface
module cc9_a(cc9_i.m x, input [7:0] a); assign x.d = x.v ? 0 : a; endmodule
module cc9_b(cc9_i.s x, input clk, output logic [7:0] q); assign x.v = 1'b1; always_ff @(posedge clk) q <= x.d; endmodule
module cc9(input clk, input [7:0] a, output logic [7:0] q); cc9_i i(); cc9_a u(.x(i), .a(a)); cc9_b v(.x(i), .clk(clk), .q(q)); endmodule
