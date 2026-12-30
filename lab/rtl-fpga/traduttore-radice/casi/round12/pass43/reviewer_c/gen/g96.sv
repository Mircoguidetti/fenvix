module g96 #(parameter R=3, C=3, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[ri%3]) break;
    acc += ((x[2] | t[ri%3][j].k) ^ t[2-i][(j+1)%3].f);
    if (t[ri%3][2-j].k) begin
     if (en[1]) begin
      acc = n[ri%3][(j+1)%3].f;
      if (|acc) begin
       n[(i+1)%3][ci%3].v[m] = n[(i+1)%3][j].f;
       n[i][ci%3].v[11:0] = t[ri%3][ci%3].k;
      end
      else begin
       n[ri%3][ci%3].k = n[ri%3][0].v;
      end
      if (en[ri%3]) continue;
     end
     n[2-i][(j+1)%3].v[1:0] = t[2-i][2].f;
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[ri%3] = t[2-i];
    n[2-i][1].f = t[2-i][2].v;
    n[(i+1)%3][ci%3].v[4:1] = t[ri%3][2].k;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
