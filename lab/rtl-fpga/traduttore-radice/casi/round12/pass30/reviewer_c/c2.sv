module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 initial q = start;
 always_ff @(posedge clk) q <= q + 1;
endmodule
module c2(input clk, output [3:0] a, b);
 cnt u0(.clk, .start(4'd2), .q(a));
 cnt u1(.clk, .start(4'd5), .q(b));
endmodule
