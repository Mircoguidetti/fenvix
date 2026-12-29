module mem4(input clk, we, input [6:0] wa, ra, input [6:0] i, input [99:0] v, output logic [7:0] q);
 logic [7:0] m [128];
 always_ff @(posedge clk) begin if (we) m[wa] <= v[i +: 8]; q <= m[ra]; end
endmodule
