module g82 #(parameter R=2, C=3, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[0][ci%3] = '{v: (n[0][ci%3].k & (acc + x[i])), f: t[ri][ci%3].k, k: |acc};
    if (i == 1) begin
     if (m[0]) begin
      n[1-i][(j+1)%3].v = n[i][ci%3].k;
      if (t[ri][ci%3].k) begin
       acc = t[i][j].f;
       acc = t[1-i][ci%3].k;
       n[ri][(j+1)%3].v = t[ri][2-j].f;
      end
     end
     else begin
      if (en[(i+1)%2]) begin
       n[ri][2-j].k = n[1][2].f;
      end
      if (t[ri][ci%3].k) break;
     end
     n[(i+1)%2][j].v[m] = t[ri][1].f;
    end
    else begin
     acc = t[ri][2].v;
    end
    n[1-i][0].k = acc;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
