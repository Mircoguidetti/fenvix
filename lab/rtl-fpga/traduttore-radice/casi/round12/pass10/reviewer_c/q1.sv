module q1(input clk, output logic [63:0][63:0] tr, input [63:0][63:0] mt);
 always_ff @(posedge clk) for (int i = 0; i < 64; i++) for (int j = 0; j < 64; j++) tr[i][j] <= mt[j][i];
endmodule
