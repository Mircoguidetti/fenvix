// t - clk=2
module t #(parameter N=16) (input clk, clr, input [N-1:0] en, input [N-1:0][7:0] a, output logic [N-1:0][7:0] y);
 typedef struct packed {logic v; logic [7:0] a;} c_t; c_t [N-1:0][N-1:0] q, n;
 always_comb begin n = q;
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
   n[i][j].v = en[i];
   if (n[i][j].v) n[i][j].a = i==0 ? a[j] : q[i-1][j].a;
   if (clr) n[i][j] = '0;
  end end
 always_ff @(posedge clk) q <= n;
 always_comb for (int i=0;i<N;i++) y[i] = q[N-1][i].a;
endmodule
