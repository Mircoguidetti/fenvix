module g146 #(parameter R=2, C=2, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[(i+1)%2][1-j].k = acc;
    if ((n[i][(j+1)%2].v | acc) == x[0]) begin
     if (i == 1) begin
      if (en[ri]) begin
       n[(i+1)%2][1].f = x[1-i];
       n[1-i][j] = '{v: t[1][ci].f, f: x[i], k: (15 | (t[i][(j+1)%2].f ^ (t[ri][ci].f | (x[ri] - t[1][j].v)))) == acc};
       n[ri][j].k = (x[i] ^ x[(i+1)%2]);
      end
      else begin
       n[1-i][(j+1)%2].v = n[0][ci].k;
       n[ri][ci].k = ((t[ri][(j+1)%2].v | x[1]) - t[ri][(j+1)%2].v);
      end
      if (en[(i+1)%2]) begin
       n[i][1-j].k = t[(i+1)%2][ci].k;
       acc = ((n[ri][1-j].k - n[ri][j].k) + t[ri][ci].k);
       n[1][(j+1)%2].k = n[0][j].v;
      end
     end
     n[(i+1)%2][0].f = t[i][(j+1)%2].f;
    end
    if (m[0]) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
