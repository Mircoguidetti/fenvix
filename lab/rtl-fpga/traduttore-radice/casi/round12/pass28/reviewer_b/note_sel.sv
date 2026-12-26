module note_sel(input clk, input [3:0][31:0] d, input [3:0] v, input [1:0] p, output logic [31:0] q);
always_ff @(posedge clk) for (int j = 0; j < 4; j++) begin automatic int k = (j + p) % 4; if (v[k]) q <= d[k]; end
endmodule
