module t #(parameter N=64, W=24)(input logic clk, rst, we, input logic [5:0] wa, input logic [W-1:0] d, m, input logic [W-1:0] key, output logic hit, output logic [5:0] idx, output logic [N-1:0] mv, output logic multi);
 logic [W-1:0] tg [N], ms [N]; logic [N-1:0] v; always_ff @(posedge clk) if (rst) v <= '0; else if (we) begin tg[wa] <= d; ms[wa] <= m; v[wa] <= |d; end
 always_comb begin for (int i=0;i<N;i++) mv[i] = v[i] && ((tg[i] ^ key) & ms[i]) == 0; idx = 0; for (int i=N-1;i>=0;i--) if (mv[i]) idx = i; hit = |mv; multi = !$onehot0(mv); end endmodule
