module note_sel3(input clk, input [3:0][31:0] d, input [3:0] v, input [1:0] p, output logic [31:0] q);
always_ff @(posedge clk) for (int j = 0; j < 4; j++) begin automatic logic [1:0] k = 2'(j + p); if (v[k]) q <= d[k]; end
endmodule
