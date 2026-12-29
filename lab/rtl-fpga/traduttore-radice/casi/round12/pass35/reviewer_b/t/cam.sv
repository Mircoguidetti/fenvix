module cam #(parameter N = 64, W = 32)(input logic clk, rst, we, inv, input logic [5:0] wa, input logic [W-1:0] wd, wm, k, output logic hit, multi, output logic [5:0] ix, output logic [6:0] cnt);
logic [W-1:0] t [N], m [N]; logic [N-1:0] v, h; always_ff @(posedge clk) if (rst) v <= '0; else if (we) begin t[wa] <= wd; m[wa] <= wm; v[wa] <= !inv; end
for (genvar i = 0; i < N; i++) assign h[i] = v[i] && ((t[i] ^ k) & m[i]) == 0;
always_comb begin ix = 0; hit = |h; for (int i = N-1; i >= 0; i--) if (h[i]) ix = 6'(i); cnt = $countones(h); multi = cnt > 1; end endmodule