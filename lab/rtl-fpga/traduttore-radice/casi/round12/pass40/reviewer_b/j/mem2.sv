module mem2(input clk, we, input [5:0] wa, ra, input [1:0] i, input [99:0] v, output logic [7:0] q);
 logic [7:0] m [64];
 always_ff @(posedge clk) begin if (we) m[wa] <= v[{5'd5, i} +: 8]; q <= m[ra]; end
endmodule
