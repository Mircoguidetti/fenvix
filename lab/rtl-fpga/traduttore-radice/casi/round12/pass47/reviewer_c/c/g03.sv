// CAM 128 x 48 with ternary mask, priority hit, age replacement by tree PLRU
module g03 #(parameter int E = 128, K = 48) (input logic clk, rst_n, input logic s, input logic [K-1:0] k, output logic h, output logic [6:0] hi, output logic multi, input logic we, input logic [K-1:0] wk, wm, input logic auto_, input logic [6:0] wa, output logic [6:0] vic);
  logic [K-1:0] key [E], msk [E]; logic [E-1:0] v, mt; logic [E-2:0] pl; logic [6:0] a;
  always_comb begin for (int i = 0; i < E; i++) mt[i] = v[i] && ((key[i] ^ k) & msk[i]) == '0; h = s && |mt; hi = '0; for (int i = E-1; i >= 0; i--) if (mt[i]) hi = 7'(i); multi = (mt & (mt - 1'b1)) != 0; end
  always_comb begin int n; n = 0; for (int l = 0; l < 7; l++) begin vic[6-l] = pl[n]; n = 2*n + 1 + int'(pl[n]); end end
  assign a = auto_ ? vic : wa;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v <= '0; pl <= '0; end else begin automatic logic [6:0] t = we ? a : hi; if (we) v[a] <= 1; if (we || h) begin automatic int n = 0; for (int l = 0; l < 7; l++) begin pl[n] <= !t[6-l]; n = 2*n + 1 + int'(t[6-l]); end end end
  always_ff @(posedge clk) if (we) begin key[a] <= wk; msk[a] <= wm; end
endmodule
