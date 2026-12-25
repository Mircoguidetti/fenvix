module one64(input clk, rst, input [5:0] i, j, input [63:0] we, output logic [63:0] q, rdy); logic [63:0][63:0] m, n;
 always_comb begin n = m; for (int g=0;g<64;g++) if (we[g]) n[i][g] = 1; for (int r=0;r<64;r++) n[r][j] = 0; end
 always_ff @(posedge clk) if (rst) m <= 0; else m <= n; assign q = m[j]; always_comb for (int r=0;r<64;r++) rdy[r] = ~|m[r]; endmodule
