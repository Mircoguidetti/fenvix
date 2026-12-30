// t - clk=2
module t #(parameter N=16) (input clk, clr, input [N-1:0] en, input [N-1:0][7:0] a, output logic [N-1:0][7:0] y);
 typedef struct packed {logic v; logic [39:0] a;} c_t; c_t [N-1:0][N-1:0] q, n;
 always_comb begin n = q; if (en[0])
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
   n[i][j].v = j==0 ? en[i] : q[i][j-1].v;
   n[i][j].a = j==0 ? a[i] : q[i][j-1].a;
   if (clr) n[i][j] = '0;
  end end
 always_ff @(posedge clk) q <= n;
 always_comb for (int i=0;i<N;i++) y[i] = q[i][N-1].a;
endmodule
