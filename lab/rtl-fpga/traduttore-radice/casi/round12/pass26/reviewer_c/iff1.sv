module iff1(input clk, input en, input f, input [7:0] a, output logic [7:0] q);
logic l; always_latch if (en) l = f;
always_ff @(posedge clk iff l) q <= q + a;
endmodule
