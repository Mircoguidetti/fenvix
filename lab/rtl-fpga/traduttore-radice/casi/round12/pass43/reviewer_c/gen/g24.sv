module g24 #(parameter R=4, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[ri][ci%3].k) begin
     if (|acc) begin
      if (n[1][2].k) continue;
      acc += t[ri][2-j].f;
      if (n[3-i][j].k) begin
       n[1][2-j] = t[(i+1)%4][ci%3];
       n[3-i][(j+1)%3].k = 0;
      end
      else begin
       n[i][(j+1)%3] = '{v: t[1][2-j].k, f: t[3-i][ci%3].f, k: j < 2-j};
       n[i][0].k = n[i][ci%3].f;
      end
     end
     else begin
      if (j < 2) begin
       n[3-i][2-j].k = (acc + ((t[ri][2-j].k & x[3-i]) + t[i][(j+1)%3].v));
       n[1][(j+1)%3].v[14:0] = n[i][ci%3].v;
      end
      else begin
       n[(i+1)%4][(j+1)%3] = '{v: acc, f: acc, k: j < 2};
      end
      if (t[ri][1].k == t[(i+1)%4][0].v) begin
       acc = t[3-i][j].f;
       n[ri][1].k = (((t[i][2-j].v & x[3-i]) & t[i][2-j].f) - x[3-i]);
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
