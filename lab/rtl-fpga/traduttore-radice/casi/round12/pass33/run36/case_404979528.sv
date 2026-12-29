module mcase_404979528(input clk, e, input [69:0] a = 5, output logic [69:0] q); /*verilator public_module*/
 localparam K = 0; logic k;
 function automatic logic [69:0] f(input logic [69:0] x); return x ^ 3; endfunction
 logic [69:0] t0 = a; logic [69:0] r = t0 + 1;
 always_ff @(posedge clk) begin r <= r ^ a; end 
 assign q = r ^ k;
endmodule
module ccase_404979528(input clk, e, output logic [69:0] o = 6);  endmodule
module hcase_404979528(input clk, e, input [69:0] a = 4, output [69:0] q); mcase_404979528 u(.clk, .e, .a(a), .q); endmodule
module case_404979528(input clk, e, input [69:0] i, output [69:0] q0, q1);
 localparam logic [69:0] P = 70'd5;
 logic [69:0] w; assign w[0] = 0; always_ff @(posedge clk) w2 <= i; logic [69:0] w2;
 mcase_404979528 u0(.clk, .e, .q(q0), .a(w));
 mcase_404979528 u1(.clk, .e, .q(q1), .a(w));
 
endmodule
