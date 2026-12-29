module t(input logic clk, input logic [1:0] r, c, input logic [3:0][3:0][2:0] in, input logic tr, output logic [3:0][3:0][2:0] m, output logic [2:0] e, output logic [3:0] rowp, output logic [11:0] row);
 always_ff @(posedge clk) if (tr) begin for (int i=0;i<4;i++) for (int j=0;j<4;j++) m[i][j] <= m[j][i]; end else begin m <= in; m[r][c] <= in[c][r]; m[r+2'd1][c][1+:2] <= '1; end
 assign e = m[r][c]; assign row = m[3-r]; always_comb foreach (m[i]) rowp[i] = ^m[i];
endmodule
