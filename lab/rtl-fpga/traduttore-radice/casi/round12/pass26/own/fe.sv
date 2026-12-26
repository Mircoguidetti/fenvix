module fe(input clk, input [1:0][3:0][31:0] q, output logic [31:0] x, z);
always_comb begin x = '0; foreach (q[i, j]) x ^= q[i][j]; end
always_comb begin z = '0; for (int i = 0; i < 2; i++) for (int j = 0; j < 4; j++) z ^= q[i][j]; end
endmodule
