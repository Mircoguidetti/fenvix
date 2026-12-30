// attention KV-cache controller: valid bitmap, LRU matrix, priority + age, hash, CAM with ternary mask, free-list
module h2 #(parameter int W = 8, T = 12) (input logic clk, rst_n, lk, input logic [T-1:0] tg, input logic [T-1:0] msk, input logic al, inv, input logic [$clog2(W)-1:0] inv_i, output logic hit, output logic [$clog2(W)-1:0] way, vic, output logic [$clog2(W):0] free, output logic mh, output logic [7:0] hs, output logic [15:0] age_max);
  typedef struct packed { logic v; logic [T-1:0] t; logic [T-1:0] m; } e_t; e_t e [W]; logic [W-1:0][W-1:0] lru; logic [W-1:0] h, inval, old; logic [W-1:0][15:0] age;
  always_comb begin foreach (e[i]) h[i] = e[i].v && ((e[i].t ^ tg) & ~e[i].m) == '0; hit = lk && |h; mh = $countones(h) > 1; way = '0; for (int i = W - 1; i >= 0; i--) if (h[i]) way = $clog2(W)'(i); end
  always_comb begin inval = '0; for (int i = 0; i < W; i++) begin inval[i] = !e[i].v; old[i] = lru[i] == '0; end vic = '0; if (|inval) begin for (int i = W-1; i >= 0; i--) if (inval[i]) vic = i[$clog2(W)-1:0]; end else foreach (old[i]) if (old[i]) vic = i; end
  function automatic logic [7:0] hf(input logic [T-1:0] x); logic [7:0] y; y = 8'hA5; for (int i = 0; i < T; i += 3) y = {y[4:0], y[7:5]} ^ {5'b0, x[i +: 3]} + 8'(i); return y; endfunction
  assign hs = hf(tg);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (e[i]) e[i] <= '0; lru <= '0; free <= W; age <= '0; end else begin logic u; logic [$clog2(W)-1:0] w; u = hit | al; w = hit ? way : vic;
      if (u) for (int i = 0; i < W; i++) for (int j = 0; j < W; j++) if (i == w) lru[i][j] <= j != w; else if (j == w) lru[i][j] <= 1'b0;
      for (int i = 0; i < W; i++) if (u && w == i) age[i] <= 0; else if (!(&age[i])) age[i] <= age[i] + 1;
      if (al && !hit) e[vic] <= '{v: 1'b1, t: tg, m: msk}; if (inv) e[inv_i].v <= 1'b0;
      free <= free - ($clog2(W)+1)'(al && !hit && !e[vic].v) + ($clog2(W)+1)'(inv && e[inv_i].v && !(al && !hit && vic == inv_i)); end
  always_comb begin age_max = '0; foreach (age[i]) if (e[i].v && age[i] > age_max) age_max = age[i]; end
endmodule
