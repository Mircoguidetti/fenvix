module t1 #(parameter N = 4, W = 64)(input clk, rst_n, input [1:0] we, input [7:0] wa [2], ra, input [W-1:0][7:0] d [2], input [W-1:0] be, output logic [W-1:0][7:0] q);
 logic [W-1:0][7:0] rf [N], n [N];
 always_comb begin n = rf; for (int p = 0; p < 2; p++) for (int b = 0; b < W; b++) if (we[p] && be[b]) n[wa[p] % N][b] = d[p][b]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) rf[i] <= '0; else rf <= n;
 assign q = rf[ra % N];
endmodule
