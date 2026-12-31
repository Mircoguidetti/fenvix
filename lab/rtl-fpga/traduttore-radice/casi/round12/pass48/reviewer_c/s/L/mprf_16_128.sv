module t #(parameter WP = 16, RP = 8, D = 128, W = 32, A = $clog2(D)) (input logic clk, input logic [WP-1:0] we, input logic [WP-1:0][A-1:0] wa, input logic [WP-1:0][W-1:0] wd, input logic [RP-1:0][A-1:0] ra, output logic [RP-1:0][W-1:0] rd);
  logic [W-1:0] r [D]; always_ff @(posedge clk) for (int i = 0; i < WP; i++) if (we[i] && wa[i] != 0) r[wa[i]] <= wd[i];
  always_comb for (int i = 0; i < RP; i++) begin rd[i] = ra[i] == 0 ? '0 : r[ra[i]]; for (int j = 0; j < WP; j++) if (we[j] && wa[j] == ra[i] && ra[i] != 0) rd[i] = wd[j]; end
endmodule
