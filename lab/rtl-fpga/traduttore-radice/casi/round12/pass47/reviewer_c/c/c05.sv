// issue/scoreboard with tables, free list, rename map checkpoints
module c05 #(parameter int P = 64, A = 32, WD = 4) (input logic clk, rst_n, input logic [WD-1:0] v, input logic [WD-1:0][4:0] rd, rs, output logic [WD-1:0][5:0] pd, ps, input logic [WD-1:0] cv, input logic [WD-1:0][5:0] cp, output logic stall, input logic ck, rb, input logic [1:0] cid);
  logic [5:0] map [A]; logic [5:0] cks [4][A]; logic [P-1:0] free, fck [4], busy; logic [5:0] nx [WD]; logic [WD-1:0] ok;
  always_comb begin logic [P-1:0] f; f = free; for (int i = 0; i < WD; i++) begin nx[i] = '0; ok[i] = 0; for (int j = P-1; j >= 0; j--) if (f[j]) begin nx[i] = 6'(j); ok[i] = 1; end if (v[i] && ok[i]) f[nx[i]] = 0; end stall = |(v & ~ok); end
  always_comb for (int i = 0; i < WD; i++) begin ps[i] = map[rs[i]]; for (int j = 0; j < i; j++) if (v[j] && rd[j] == rs[i]) ps[i] = nx[j]; pd[i] = nx[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < A; i++) map[i] <= 6'(i); free <= {32'hffffffff, 32'b0}; busy <= '0; end
    else if (rb) begin map <= cks[cid]; free <= fck[cid]; end
    else begin automatic logic [P-1:0] f = free; if (!stall) for (int i = 0; i < WD; i++) if (v[i]) begin map[rd[i]] <= nx[i]; f[nx[i]] = 0; busy[nx[i]] <= 1; end
      for (int i = 0; i < WD; i++) if (cv[i]) begin f[cp[i]] = 1; busy[cp[i]] <= 0; end free <= f; if (ck) begin cks[cid] <= map; fck[cid] <= f; end end
endmodule
