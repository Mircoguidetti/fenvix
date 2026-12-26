module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 wire [3:0] w = start; initial q = w; always_ff @(posedge clk) q <= q + 1;
endmodule
module c8(input clk, output [3:0] a); cnt u0(.clk, .start(4'd2), .q(a)); endmodule
