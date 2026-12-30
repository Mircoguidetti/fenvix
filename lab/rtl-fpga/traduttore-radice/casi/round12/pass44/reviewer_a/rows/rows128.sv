module t #(parameter N=128)(input clk, clr, input [N-1:0] en, hold, input [N-1:0][15:0] x, y, input [$clog2(N)-1:0] r, output logic [N-1:0][15:0] q);
 logic [N-1:0][15:0] s [N], n [N];
 always_comb begin n = s;
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
   if (en[i]) n[i][j] = n[i][j] + x[i];
   if (!hold[j]) n[i][j] = n[i][j] ^ y[j];
   if (clr) n[i][j] = '0;
  end end
 always_ff @(posedge clk) s <= n;
 assign q = s[r];
endmodule
