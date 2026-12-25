module t32(input clk, output logic [31:0][31:0] tr, input [31:0][31:0] mt);
 always_ff @(posedge clk) for (int i = 0; i < 32; i++) for (int j = 0; j < 32; j++) tr[i][j] <= mt[j][i];
endmodule
