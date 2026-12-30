module g11 #(parameter R=3, C=4, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (j < j) begin
     n[ri%3][ci].f = (2 - n[i][(j+1)%4].k);
     if (|acc) begin
      n[ri%3][ci].v[m] = t[0][2].v;
      if (|acc) continue;
     end
    end
    else begin
     if (n[i][j].k) begin
      if (t[(i+1)%3][j].k) begin
       n[i][ci] = t[i][3-j];
       n[(i+1)%3][ci].v = t[ri%3][1].f;
      end
      if (|acc) continue;
     end
     else begin
      n[i][ci].f = (t[ri%3][j].v ^ n[2-i][2].f);
      n[ri%3][j].k = t[ri%3][ci].k;
     end
    end
    n[(i+1)%3][(j+1)%4].k = n[ri%3][ci].v;
    if (i == i) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
