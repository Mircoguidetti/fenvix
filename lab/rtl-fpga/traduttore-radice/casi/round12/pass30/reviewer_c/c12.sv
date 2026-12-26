module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 initial q = start;
 always_ff @(posedge clk) q <= q + 1;
endmodule
module c12(input clk, input [3:0] d, output [3:0] a);
 logic [3:0] cfg = 4'd2; always_ff @(posedge clk) cfg <= d;
 cnt u0(.clk, .start(cfg), .q(a));
endmodule
