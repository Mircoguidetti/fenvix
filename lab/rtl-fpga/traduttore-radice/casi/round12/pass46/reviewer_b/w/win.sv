module win #(H=64, W=64) (input clk, rst, input we, input [5:0] r, c, input [7:0] d, input [5:0] y, x, output logic [2:0][2:0][7:0] w, output logic [11:0] s, input clr);
 logic [7:0] f [H][W]; always_ff @(posedge clk) begin if (clr) begin for (int i=0;i<H;i++) f[i][c] <= 0; end else if (we) f[r][c] <= d; for (int i=0;i<3;i++) for (int j=0;j<3;j++) w[i][j] <= (y + i - 1 >= 0 && y + i - 1 < H && x + j - 1 >= 0 && x + j - 1 < W) ? f[y+i-1][x+j-1] : 8'd0; end
 always_comb begin s = 0; for (int i=0;i<3;i++) for (int j=0;j<3;j++) s += w[i][j]; end
endmodule
