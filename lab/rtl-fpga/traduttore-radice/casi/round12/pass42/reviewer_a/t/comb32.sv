module t(input clk, rst, en, input [31:0][7:0] a, input [7:0] r, c, output logic signed [31:0] y);
 logic [31:0][31:0][31:0] s, n;
 always_comb begin n = s; for (int i = 0; i < 32; i++) for (int j = 0; j < 32; j++) if (en && a[i][j%8]) n[i][j] = n[i][j] + 32'(a[i]); end
 always_ff @(posedge clk) if (rst) s <= '0; else s <= n;
 assign y = s[r][c]; endmodule
