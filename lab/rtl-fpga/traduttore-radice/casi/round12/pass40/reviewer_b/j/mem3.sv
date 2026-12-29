module mem3(input clk, we, input [6:0] wa, ra, input [1:0] i, input [99:0] v, output logic [7:0] q);
 logic [7:0] m [128]; logic [7:0] r;
 always_ff @(posedge clk) begin r <= v[{5'd5, i} +: 8]; if (we) m[wa] <= r; q <= m[ra]; end
endmodule
