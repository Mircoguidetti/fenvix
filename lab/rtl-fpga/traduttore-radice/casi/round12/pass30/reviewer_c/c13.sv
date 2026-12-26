module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 initial q = start;
 always_ff @(posedge clk) q <= q + 1;
endmodule
module c13(input clk, input [3:0] d, output [3:0] a, b);
 cnt u0(.clk, .start(d + 4'd2), .q(a)); cnt u1(.clk, .start(d), .q(b));
endmodule
