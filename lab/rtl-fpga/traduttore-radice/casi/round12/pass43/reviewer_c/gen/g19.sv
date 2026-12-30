module g19 #(parameter R=4, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][1].f = ((acc & n[(i+1)%4][ci].k) | n[0][j].k);
    if (i == 3) begin
     if (j < ci) break;
     n[(i+1)%4][(j+1)%2].v[3:1] = 1;
     if (i == 0) begin
      if (j < ci) begin
       acc = t[ri][(j+1)%2].f;
       n[ri][0].f = n[(i+1)%4][ci].k;
      end
      if (i == 0) begin
       acc += t[2][(j+1)%2].v;
       acc = (37 + x[3-i]);
       n[i][ci].v[14:3] = t[ri][1-j].f;
      end
     end
    end
    if (m[0]) begin
     if (m[0]) begin
      n[3][(j+1)%2].v[3:0] = x[ri];
      if (t[ri][ci].k) begin
       n[ri][ci].k = 1;
       n[i][1].f = x[i];
      end
      else begin
       n[(i+1)%4][0].k = acc;
       n[i][j].v[m] = acc;
      end
      n[3-i][(j+1)%2].v = t[i][1-j].k;
     end
     if (acc < 8) begin
      acc = n[ri][0].f;
     end
     else begin
      n[i][j].k = t[i][1].f;
      if (m[0]) begin
       n[i][1].v[8:1] = x[ri];
       n[ri] = t[2];
       n[(i+1)%4][j].f = 7;
      end
      if (en[(i+1)%4]) continue;
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri][j].v = t[3-i][1-j].f;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
