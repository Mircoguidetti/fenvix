module popc #(W=4096) (input clk, input [W-1:0] a, w, input [11:0] sh, output logic [12:0] n, output logic [W-1:0] r, output logic [11:0] lz, output logic any);
 always_ff @(posedge clk) begin n <= $countones(a ~^ w); r <= (a << sh) | (a >> (W - sh)); any <= 0; lz <= 0; for (int i=0;i<W;i++) if (a[i]) begin lz <= W-1-i; any <= 1; end end
endmodule
