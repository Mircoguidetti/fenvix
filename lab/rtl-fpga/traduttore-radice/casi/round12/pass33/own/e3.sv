module sub(input clk, input [7:0] a = 5, output logic [7:0] q); /*verilator public_module*/
 logic [7:0] t0 = a; logic [7:0] r = t0 + 1; always_ff @(posedge clk) r <= r ^ a; assign q = r;
endmodule
module e3(input clk, output [7:0] q0); logic [7:0] w; assign w = 0; sub u0(.clk, .q(q0), .a(w)); endmodule
