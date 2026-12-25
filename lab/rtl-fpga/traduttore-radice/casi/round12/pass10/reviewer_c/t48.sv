module t48(input clk, output logic [47:0][47:0] tr, input [47:0][47:0] mt);
 always_ff @(posedge clk) for (int i = 0; i < 48; i++) for (int j = 0; j < 48; j++) tr[i][j] <= mt[j][i];
endmodule
