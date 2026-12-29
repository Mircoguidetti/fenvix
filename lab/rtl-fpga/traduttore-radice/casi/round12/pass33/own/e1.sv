module sub(input clk, input [69:0] a = 5, output logic [69:0] q); /*verilator public_module*/
 logic [69:0] t0 = a; logic [69:0] r = t0 + 1; always_ff @(posedge clk) r <= r ^ a; assign q = r;
endmodule
module e1(input clk, output [69:0] q0); logic [69:0] w; assign w = 0; sub u0(.clk, .q(q0), .a(w)); endmodule
