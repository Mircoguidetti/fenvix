module sched #(E=32, R=64, I=4) (input clk, rst, input [1:0] iv, input [1:0][5:0] s1, s2, dd, input [I-1:0] wk, input [I-1:0][5:0] wt, output logic [1:0] gv, output logic [1:0][5:0] gd, output logic rdy);
 logic [E-1:0] v, r1, r2; logic [5:0] t1 [E], t2 [E], td [E]; logic [E-1:0][E-1:0] older; logic [R-1:0] busy; logic [E-1:0] cand, pick0, pick1, fr; logic [4:0] f0, f1;
 function automatic logic [E-1:0] oldest(input logic [E-1:0] c, input logic [E-1:0][E-1:0] o); for (int i = 0; i < E; i++) oldest[i] = c[i] & ~|(c & o[i]); endfunction
 function automatic logic [4:0] enc(input logic [E-1:0] x); enc = 0; for (int i = 0; i < E; i++) enc |= {5{x[i]}} & 5'(i); endfunction
 always_comb begin cand = v & r1 & r2; pick0 = oldest(cand, older); pick1 = oldest(cand & ~pick0, older); fr = ~v; f0 = enc(fr & -fr); fr &= fr - 1; f1 = enc(fr & -fr); rdy = |fr; gv = {|pick1, |pick0}; gd = {td[enc(pick1)], td[enc(pick0)]}; end
 always_ff @(posedge clk) if (rst) begin v <= 0; busy <= 0; end else begin
  v <= v & ~pick0 & ~pick1; for (int e = 0; e < E; e++) for (int w = 0; w < I; w++) if (wk[w]) begin if (t1[e] == wt[w]) r1[e] <= 1; if (t2[e] == wt[w]) r2[e] <= 1; end for (int w = 0; w < I; w++) if (wk[w]) busy[wt[w]] <= 0;
  if (rdy) for (int k = 0; k < 2; k++) if (iv[k]) begin automatic logic [4:0] f = k ? f1 : f0; v[f] <= 1; t1[f] <= s1[k]; t2[f] <= s2[k]; td[f] <= dd[k]; r1[f] <= ~busy[s1[k]]; r2[f] <= ~busy[s2[k]]; busy[dd[k]] <= 1; older[f] <= v; for (int e = 0; e < E; e++) older[e][f] <= 0; if (k == 1 && iv[0]) older[f][f0] <= 1; end end
endmodule
