module g164 #(parameter R=2, C=4, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[(i+1)%2][3-j].k) begin
     n[ri][ci].v[1:1] = acc;
     n[i][1] = n[i][3-j];
     n[ri][(j+1)%4] = t[(i+1)%2][3-j];
    end
    else begin
     if (|acc) begin
      if ((3 | n[ri][ci].f) >= t[(i+1)%2][j].f) begin
       n[ri][(j+1)%4].f = t[i][ci].v;
       n[0][ci].k = 1;
       acc = x[ri];
      end
      n[ri][0].f = (t[ri][j].f + n[ri][ci].f);
      n[1][j].v[m] = (x[1] ^ t[1-i][j].f);
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%2][ci].v = (acc - t[i][ci].k);
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
