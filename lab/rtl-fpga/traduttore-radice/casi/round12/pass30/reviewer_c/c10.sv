module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 initial begin q = 0; if (start > 4) q = 7; end always_latch if (clk) q = q;
endmodule
module c10(input clk, output [3:0] a); cnt u0(.clk, .start(4'd2), .q(a)); endmodule
