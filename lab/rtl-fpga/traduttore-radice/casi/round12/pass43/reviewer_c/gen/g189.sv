module g189 #(parameter R=3, C=4, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri%3][(j+1)%4].f = t[ri%3][0].f;
    if (t[ri%3][(j+1)%4].k) begin
     n[i][3-j] = n[i][ci];
     n[2-i][ci].v = x[i];
     n[ri%3][j].f = t[2-i][ci].v;
    end
    if ((x[ri%3] - acc) < x[i]) begin
     n[2-i] = t[(i+1)%3];
     n[ri%3][ci].v = acc;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
