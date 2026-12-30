module g170 #(parameter R=3, C=4, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[0][ci] = '{v: x[2-i], f: x[(i+1)%3], k: |acc};
    if (t[ri%3][3-j].f < acc) continue;
    n[ri%3][3-j].v[5:0] = t[2-i][ci].v;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[i][ci].k) break;
    if (j < (j+1)%4) begin
     if (en[(i+1)%3]) continue;
     n[i][0].v[1:1] = acc;
    end
    else begin
     if (j < ci) begin
      if (en[(i+1)%3]) begin
       n[ri%3][ci].v = t[ri%3][j].f;
       acc = n[i][j].k;
       n[2-i][j].f = acc;
      end
      if (en[i]) begin
       n[2-i][ci].f = x[2-i];
       n[(i+1)%3][3-j].v = n[ri%3][(j+1)%4].v;
       n[i][0].f = n[0][ci].v;
      end
      else begin
       acc += (acc & n[2-i][3-j].f);
      end
     end
     if (|acc) begin
      n[(i+1)%3][(j+1)%4].v[2:2] = x[i];
      if (en[ri%3]) begin
       n[i][2].k = t[2][ci].k;
       n[2-i][3-j].f = acc;
       n[ri%3][3-j].k = 1;
      end
     end
     n[ri%3][2].v[m] = (n[(i+1)%3][(j+1)%4].v + acc);
    end
    acc = 8;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
