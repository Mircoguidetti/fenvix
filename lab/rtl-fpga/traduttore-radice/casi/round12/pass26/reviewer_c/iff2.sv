module iff2(input clk, input en, input f, input [7:0] a, output logic [7:0] q);
always_ff @(posedge clk iff en) q <= q + a;
endmodule
