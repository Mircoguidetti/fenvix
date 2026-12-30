module g90 #(parameter R=2, C=4, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) begin
     n[ri][j].k = 1;
     acc = 3;
    end
    else begin
     if (en[i]) continue;
     if (n[(i+1)%2][j].k) begin
      if (|acc) begin
       n[ri][ci].f = (4 | (6 | ((t[1][ci].f & t[1][j].v) - t[(i+1)%2][ci].k)));
       n[1-i][2] = n[i][2];
       n[0][ci] = t[(i+1)%2][(j+1)%4];
      end
      if (j < 0) begin
       acc = acc;
       n[i][2].k = 1;
      end
      else begin
       n[0][(j+1)%4].v[3:0] = n[ri][2].f;
      end
      if (j < ci) begin
       n[(i+1)%2][(j+1)%4].k = ((t[ri][(j+1)%4].v ^ n[(i+1)%2][1].f) ^ t[0][3-j].f);
      end
      else begin
       n[ri][ci].f = x[ri];
       n[ri][j].f = t[ri][j].f;
       n[1][ci].v = 8;
      end
     end
    end
    if (t[1-i][(j+1)%4].k) begin
     n[(i+1)%2][ci].v[2:0] = (acc - n[1-i][0].f);
     if (m[0]) begin
      n[1-i][1].v = n[ri][ci].f;
      if (m[0]) begin
       acc = t[0][j].f;
       acc = acc;
       n[1-i][ci].f = acc;
      end
      else begin
       n[0][ci].v[1:0] = t[ri][ci].f;
       n[i][(j+1)%4].k = 1;
       n[1-i][3-j].f = t[i][2].v;
      end
      if (m[0]) begin
       acc = (63 & n[i][3-j].f);
      end
     end
     else begin
      acc += x[ri];
     end
    end
    else begin
     if (m[0]) continue;
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (j < ci) continue;
    if (t[ri][ci].f < x[1-i]) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
