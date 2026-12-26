module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 initial if (start == 9) q = 1; else q = 3; always_ff @(posedge clk) q <= q + 2;
endmodule
module c9(input clk, output [3:0] a); cnt u0(.clk, .start(4'd2), .q(a)); endmodule
