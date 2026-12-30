module g70 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[1]) begin
     if (t[1-i][1].k) begin
      n[(i+1)%2][2-j].v[8:1] = x[(i+1)%2];
     end
     else begin
      n[ri][j] = '{v: acc, f: (t[(i+1)%2][ci%3].k - 4), k: i == (i+1)%2};
      if (i == ri) begin
       n[1-i][2-j].v = acc;
       n[i][ci%3].v = t[ri][ci%3].v;
       acc = t[ri][2-j].f;
      end
      if (t[i][j].f < t[0][j].f) continue;
     end
    end
    if (i == 1-i) begin
     if (|acc) begin
      if (en[(i+1)%2]) continue;
      if (j < 2) begin
       n[1-i][2-j].f = t[1][ci%3].k;
      end
      else begin
       n[1-i][0].k = 1;
       n[1][j] = t[ri][ci%3];
      end
      if (m[0]) continue;
     end
     else begin
      n[ri][ci%3].f = x[1];
     end
     n[1][2-j].v = t[i][ci%3].v;
     if (|acc) begin
      acc = (x[ri] & t[1][1].k);
     end
     else begin
      if (en[ri]) continue;
      if (j < 2) break;
      n[1-i][(j+1)%3] = t[0][ci%3];
     end
    end
    n[ri][(j+1)%3].v[5:2] = x[(i+1)%2];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
