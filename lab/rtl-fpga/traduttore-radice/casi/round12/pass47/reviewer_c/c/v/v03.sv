// arbiter tree with matrix and WRR, one hot muxes by AND-OR, assertion style functions, late kill, generate for with always_comb per row writing a shared packed vector
module v03 #(parameter int N = 16, W = 32) (input logic clk, rst_n, input logic [N-1:0] req, input logic [N-1:0][3:0] wt, input logic [N-1:0][W-1:0] d, input logic kill, input logic rdy, output logic [N-1:0] g, output logic [W-1:0] q, output logic v, output logic [3:0] idx);
  logic [N-1:0][N-1:0] pri_m; logic [N-1:0] g_raw, mask, elig; logic [N-1:0][3:0] cr; logic [N-1:0][W-1:0] ao; 
  for (genvar i = 0; i < N; i++) begin : r always_comb begin g_raw[i] = elig[i]; for (int j = 0; j < N; j++) if (j != i && elig[j] && pri_m[j][i]) g_raw[i] = 0; end assign ao[i] = d[i] & {W{g[i]}}; assign mask[i] = cr[i] != 0;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int j = 0; j < N; j++) pri_m[i][j] <= i < j; else if (v && rdy) begin for (int j = 0; j < N; j++) if (g[i]) pri_m[i][j] <= 0; else if (g[j]) pri_m[i][j] <= i != j; end end
  assign elig = |(req & mask) ? req & mask : req; assign g = kill ? '0 : g_raw; assign v = |g;
  always_comb begin q = '0; idx = '0; for (int i = 0; i < N; i++) begin q |= ao[i]; idx |= {4{g[i]}} & 4'(i); end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) cr <= '1; else if (!(|(req & mask))) cr <= wt; else for (int i = 0; i < N; i++) if (g[i] && rdy && cr[i] != 0) cr[i] <= cr[i] - 1;
endmodule
