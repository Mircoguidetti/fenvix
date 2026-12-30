module g50 #(parameter R=3, C=3, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (en[ri%3]) begin
     if (((n[ri%3][2].v + ((10 | t[ri%3][(j+1)%3].f) | t[(i+1)%3][ci%3].k)) ^ x[0]) < (15 | (((t[i][ci%3].k ^ t[2][ci%3].v) - (t[(i+1)%3][1].k ^ t[i][(j+1)%3].k)) & x[ri%3]))) break;
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][0].k = 0;
    n[i] = t[0];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
