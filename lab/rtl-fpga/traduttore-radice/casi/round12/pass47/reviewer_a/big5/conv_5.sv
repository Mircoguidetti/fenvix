module t(input clk, input v, input signed [7:0][7:0] px, input signed [4:0][4:0][7:0] w, output logic signed [23:0] y, output logic [7:0] z);
logic signed [7:0] lb [4][640]; logic signed [7:0] win [8][5][5]; logic [9:0] c; logic signed [23:0] s;
always_ff @(posedge clk) if (v) begin c <= c == 639 ? 0 : c + 1; for (int l = 0; l < 4; l++) lb[l][c] <= l == 0 ? px[0] : lb[l-1][c]; for (int h = 0; h < 8; h++) for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) win[h][i][j] <= j > 0 ? win[h][i][j-1] : i == 0 ? px[h] : h == 0 ? lb[i-1][c] : win[h][i-1][4]; end
always_comb begin s = 0; for (int h = 0; h < 8; h++) for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) s += win[h][i][j] * w[i][j]; end
always_ff @(posedge clk) begin y <= s; z <= s[23] ? 0 : |s[22:15] ? 255 : s[14:7]; end
endmodule
