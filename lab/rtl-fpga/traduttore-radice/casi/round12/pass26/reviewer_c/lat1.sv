module lat1(input clk, input en, input f, input [7:0] a, output logic [7:0] q);
logic l; always_latch if (en) l = f; wire g = clk & l;
always_ff @(posedge g) q <= q + a;
endmodule
